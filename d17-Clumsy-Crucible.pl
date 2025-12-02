#! /usr/bin/env perl
# Advent of Code 2023 Day 17 - Clumsy Crucible - complete solution
# https://adventofcode.com/2023/day/17
# https://gerikson.com/files/AoC2023/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum max/;
use Data::Dump qw/dump/;
use Test::More;
use Time::HiRes qw/gettimeofday tv_interval/;
use Array::Heap::PriorityQueue::Numeric;
sub sec_to_hms;

my $start_time = [gettimeofday];
#### INIT - load input data from file into array

my $testing = 0;
my @input;
my $file = $testing ? 'test.txt' : 'input.txt';
open( my $fh, '<', "$file" );
while (<$fh>) { chomp; s/\r//gm; push @input, $_; }

### CODE
my $part2 = $ARGV[0] // 0;

my %dirs = (
    '>' => { r => 0,  c => 1 },
    '<' => { r => 0,  c => -1 },
    '^' => { r => -1, c => 0 },
    'v' => { r => 1,  c => 0 },
);

my %turns = (
    '>' => [ '^', 'v' ],
    '<' => [ '^', 'v' ],
    '^' => [ '<', '>' ],
    'v' => [ '<', '>' ],
    ' ' => [ '<', '>', '^', 'v' ],
);

my $Map;

my @moverange = $part2 ? ( 4 .. 10 ) : ( 1 .. 3 );
my $r         = 0;
for my $line (@input) {
    my $c = 0;
    for my $v ( split( //, $line ) ) {
        $Map->{$r}{$c} = $v;
        $c++;
    }
    $r++;
}
my $height = max keys %$Map;
my $width  = max keys %{ $Map->{0} };
printf( "Running part %d ...\n", $part2 ? 2 : 1 );
say "Map size: $height x $width";

# Following code courtesy of /u/ProfONeill,
# https://old.reddit.com/r/adventofcode/comments/18k9ne5/2023_day_17_solutions/kdq82ci/

my $exit = { r => $height, c => $width };
my $visited;
my $pq   = Array::Heap::PriorityQueue::Numeric->new();
my $best = ~0;
my $bestEntry;
$pq->add( [ 0, 0, 0, ' ', undef ], 0 );
while ( my $entry = $pq->get() ) {
    my ( $heatloss, $r, $c, $lastmove, $seq ) = @$entry;
    my $manhattan = abs( $r - $exit->{r} ) + abs( $c - $exit->{c} );
    next
        if defined $visited->{$r}{$c}{$lastmove}
        and $visited->{$r}{$c}{$lastmove} <= $heatloss;
    $visited->{$r}{$c}{$lastmove} = $heatloss;
    if ( $manhattan == 0 ) {
        next if $heatloss >= $best;
        $best      = $heatloss;
        $bestEntry = $entry;
        last if keys %{ $visited->{$r}{$c} } == 2;
    }
    for my $next ( @{ $turns{$lastmove} } ) {
        my ( $dr, $dc ) = ( $dirs{$next}{r}, $dirs{$next}{c} );
        for my $movelen (@moverange) {
            my $newr = $r + $dr * $movelen;
            my $newc = $c + $dc * $movelen;
            next  if ( $newr < 0 or $newr > $height or $newc < 0 or $newc > $width );
            my $newHeatloss
                = $heatloss + sum
                map { $Map->{ $r + $dr * $_ }{ $c + $dc * $_ } }
                ( 1 .. $movelen );
            $pq->add(
                [ $newHeatloss, $newr, $newc, $next, $entry ],
                $newHeatloss
                    + abs( $newr - $exit->{r} )
                    + abs( $newc - $exit->{c} )
            );
        }

    }
}

### FINALIZE - tests and run time
if ($part2) {
    is( $best, 894, "Part 2: $best" );
} else {
    is( $best, 722, "Part 1: $best" );
}

done_testing();
say sec_to_hms(tv_interval($start_time));

### SUBS
sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

###########################################################

=pod

=head3 Day 17: Clumsy Crucible

=encoding utf8

Completed 2025-12-02.

I had to get help for this.

Score: 0

Leaderboard completion time: 20m00s

=cut
