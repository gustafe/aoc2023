#! /usr/bin/env perl
# Advent of Code 2025 Day 12 - Hot Springs - part 1 / part 2 / complete solution
# https://adventofcode.com/2025/day/12
# https://gerikson.com/files/AoC2025/UNLICENSE
###########################################################

use Modern::Perl '2015';
# useful modules
use List::Util qw/sum none/;
use Data::Dump qw/dump/;
use Test::More;
use Time::HiRes qw/gettimeofday tv_interval/;
no warnings 'recursion';
sub sec_to_hms;

my $start_time = [gettimeofday];
#### INIT - load input data from file into array

my $testing = 0;
my @input;
my $file = $testing ? 'test.txt' : 'input.txt';
open( my $fh, '<', "$file" );
while (<$fh>) { chomp; s/\r//gm; push @input, $_; }

### CODE
my %Data;
my %cache;

my $id = 1;
for my $line (@input) {
    my ( $field, $control ) = split(/\s+/, $line );
    $Data{$id} = { fld => $field,
		   ctl => [split(/,/,$control)] };
    $id++
}

my @ans = (undef, 0,0);
for my $k (sort {$a<=>$b} keys %Data) {
    if ($k % 25 ==0) {

	printf("%4d %s [%s]\n", $k, $Data{$k}->{fld}, join(',',@{$Data{$k}->{ctl}}));
	printf("     %s\n     [%s]\n", join('?', ($Data{$k}->{fld}) x 5),  join(',', (@{$Data{$k}->{ctl}}) x 5));
    }

    my $res1 =calc($Data{$k}->{fld}, 0, @{$Data{$k}->{ctl}});
    my $res2 = calc(join('?', ($Data{$k}->{fld}) x 5), 0, (@{$Data{$k}->{ctl}}) x 5);
    printf("     r1: %d\n     r2: %d\n", $res1, $res2 ) if $k % 25 == 0;


    $ans[1] +=$res1;
    $ans[2] +=$res2;

	      
#    say legal_states( $Data{$k}{fld}, $Data{$k}{ctl},0);
}
### FINALIZE - tests and run time
is($ans[1], 7118,"Part 1: ". $ans[1]);
is($ans[2], 7030194981795,"Part 2: ". $ans[2]);
done_testing();
say sec_to_hms(tv_interval($start_time));

### SUBS
sub calc {
    # this code courtesy of /u/musifter
    # https://www.reddit.com/r/adventofcode/comments/18ge41g/2023_day_12_solutions/kd0s1iu/

    # input: field to process, current potential group length, groups left to see
    my ( $field, $len, @groups ) = @_;
    # key value for memo cache
    
    my $state =join($;,$field, $len, @groups );
    return ( $cache{$state} ) if (exists $cache{ $state });

    my $ret = 0;

    if (!$field) {

	# out of input, must decide if we found a match
	# all groups accounted for, no hanging group
	$ret = 1 if ( @groups == 0 and $len == 0 );

	# check if hanging group is the size of the only remaining group
	$ret = 1 if ( @groups == 1 and $groups[0] == $len );

	return ( $cache{ $state } = $ret );
    }
    # if out of groups, check if no mandatory groups remain
    if (!@groups and $testing) {
        print "==> $field\n";

        my @tmp = ($field =~ m/^[^#]*$/);
        print '++> '.join(',',@tmp)."\n" if @tmp;
    }
    return ($cache{ $state } = ( $field =~ m/^[^#]*$/)) if (!@groups);

#    my $new_field = $field;
    # advance one character
    my $chr = substr( $field, 0, 1, '');
    if ($chr ne '.') { # '?' or '#'
	# advance, making grouping larger 
	$ret += calc( $field, $len+1, @groups );
    }
    if ($chr ne '#') { # '?' or '.'
	if ($len == 0) {
	    #  no current grouping, just advance
	    $ret += calc( $field, 0, @groups);
	} elsif ($len == $groups[0]) {
	    # current grouping matches target 
	    shift @groups;
	    $ret += calc( $field, 0, @groups);
	}
    }
    return ($cache{ $state} = $ret );

	    
}

sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

###########################################################

=pod

=head3 Day 12: Hot Springs

=encoding utf8

Much like Anakin Skywalker, I hate sand^Wrecursion. I had to get help for this one.

Score: 0

Leaderboard completion time: 22m57s

=cut
