#!/usr/bin/perl
# hr_access_sync.pl
# nightly - do not touch
# 2021-04-09 mk
use strict;
use warnings;
use DBI;
use Text::CSV;
use Net::SMTP;
use POSIX qw(strftime);
use FindBin;
use lib "$FindBin::Bin/lib";
use AccessUtil;

my $csv_file = shift || '/srv/hr-export/hr_staff_export.csv';
my $db_dsn   = 'DBI:Pg:dbname=access_control;host=acs-db.int.quellmoor.example;connect_timeout=10';
my $db_user  = 'acs_sync';
my $db_pass  = $ENV{ACS_DB_PASS} || '';
my $smtp     = 'smtp-relay-01.int.quellmoor.example';
my $notify   = 'security-team@quellmoor.example';
my $today    = strftime('%Y-%m-%d', localtime);

my $dbh = DBI->connect($db_dsn, $db_user, $db_pass, { RaiseError => 1, AutoCommit => 0 })
    or die "db: $DBI::errstr";

my $csv = Text::CSV->new({ binary => 1, sep_char => ';' });
open(my $fh, '<:encoding(UTF-8)', $csv_file) or die "cannot open $csv_file: $!";
my $hdr = $csv->getline($fh);
my %col;
@col{@$hdr} = (0 .. $#$hdr);

my ($added, $updated, $leavers) = (0, 0, 0);
my @report;

while (my $row = $csv->getline($fh)) {
    my $emp   = $row->[$col{employee_id}];
    my $name  = $row->[$col{display_name}];
    my $site  = $row->[$col{site}];
    my $dept  = $row->[$col{department}];
    my $end   = $row->[$col{end_date}] || '';
    my $badge = $row->[$col{badge_id}] || '';

    next unless $emp && $badge;

    my $sth = $dbh->prepare('SELECT badge_id, site, zone_profile, status FROM badges WHERE employee_id = ?');
    $sth->execute($emp);
    my $cur = $sth->fetchrow_hashref;

    my $profile = AccessUtil::zone_profile($site, $dept);

    if (!$cur) {
        $dbh->do('INSERT INTO badges (employee_id, badge_id, holder_name, site, zone_profile, status, updated_on)
                  VALUES (?, ?, ?, ?, ?, ?, ?)', undef,
                 $emp, $badge, $name, $site, $profile, 'active', $today);
        $added++;
        push @report, "ADD $emp $site $profile";
        next;
    }

    if ($end && $end le $today) {
        if ($cur->{status} ne 'leaver') {
            $dbh->do('UPDATE badges SET status = ?, end_date = ?, updated_on = ? WHERE employee_id = ?', undef,
                     'leaver', $end, $today, $emp);
            $leavers++;
            push @report, "LEAVER $emp end $end";
        }
        next;
    }

    if ($cur->{site} ne $site || $cur->{zone_profile} ne $profile) {
        $dbh->do('UPDATE badges SET site = ?, zone_profile = ?, updated_on = ? WHERE employee_id = ?', undef,
                 $site, $profile, $today, $emp);
        $updated++;
        push @report, "MOVE $emp $cur->{site}/$cur->{zone_profile} -> $site/$profile";
    }
}
close($fh);

# warn about badges used by more than one employee
my $dups = $dbh->selectall_arrayref(
    'SELECT badge_id, COUNT(*) FROM badges WHERE status = ? GROUP BY badge_id HAVING COUNT(*) > 1', undef, 'active');
for my $d (@$dups) {
    push @report, "DUPLICATE badge $d->[0] used $d->[1] times";
}


# housekeeping
my $tidied = AccessUtil::tidy_badges($dbh, $today);

$dbh->commit;
$dbh->disconnect;

my $body = "HR access sync $today\n\nadded $added, updated $updated, leavers $leavers, tidied $tidied\n\n"
         . join("\n", @report) . "\n";
my $mail = Net::SMTP->new($smtp, Timeout => 30) or die "smtp: $!";
$mail->mail('acs-sync@quellmoor.example');
$mail->to($notify);
$mail->data();
$mail->datasend("To: $notify\nSubject: HR access sync $today\n\n$body");
$mail->dataend();
$mail->quit;

print "done: +$added ~$updated leavers $leavers tidied $tidied\n";
exit 0;
