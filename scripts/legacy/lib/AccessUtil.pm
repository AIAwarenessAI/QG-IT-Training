package AccessUtil;
# helpers for hr_access_sync.pl
# 2021 mk
use strict;
use warnings;
use POSIX qw(strftime);
use Time::Local;

my %SITE_ZONES = (
    'HAM' => 'HAM-OFFICE',
    'TOR' => 'TOR-OFFICE',
    'SIN' => 'SIN-OFFICE',
);

my %DEPT_EXTRA = (
    'Production'     => '+PLANT',
    'IT'             => '+SERVERROOM',
    'Facilities'     => '+PLANT+ROOF',
    'Quality'        => '+PLANT+LAB',
);

sub zone_profile {
    my ($site, $dept) = @_;
    my $base = $SITE_ZONES{$site} || 'VISITOR';
    my $extra = $DEPT_EXTRA{$dept} || '';
    return $base . $extra;
}

sub _days_ago {
    my ($days, $today) = @_;
    my ($y, $m, $d) = split /-/, $today;
    my $t = timelocal(0, 0, 12, $d, $m - 1, $y) - $days * 86400;
    return strftime('%Y-%m-%d', localtime($t));
}

# tidy up old records
sub tidy_badges {
    my ($dbh, $today) = @_;
    my $cutoff = _days_ago(30, $today);
    my $n = $dbh->do('DELETE FROM badge_events WHERE badge_id IN
                        (SELECT badge_id FROM badges WHERE status = ? AND end_date < ?)', undef, 'leaver', $cutoff);
    $n += $dbh->do('DELETE FROM badges WHERE status = ? AND end_date < ?', undef, 'leaver', $cutoff);
    return $n + 0;
}

1;
