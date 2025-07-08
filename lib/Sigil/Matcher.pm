package Sigil::Matcher;

use strict;
use warnings;

=head1 NAME

Sigil::Matcher - Core regex engine for Sigil, supporting positional full and group matching with flag control.

=head1 SYNOPSIS

  use Sigil::Matcher;

  my $matcher = Sigil::Matcher->new();
  my $result  = $matcher->match($test_string, $pattern, $flags);

=head1 DESCRIPTION

This module provides advanced regex matching with structured output. It supports:
- Matching with flags: /i, /g, /m, /s, /x
- Extracting match and capture group data
- Providing positional [start..end] offsets for each match

=cut

sub new {
    my ($class) = @_;
    return bless {}, $class;
}

=head2 match

Performs regex matching using a pattern and optional flags.

=over 4

=item Parameters

  $test_str : The input string to match against
  $pattern  : The regex pattern (as a string, without slashes)
  $flags    : Optional string of flags ('i', 'g', 'm', etc.)

=item Returns

A hashref:

  {
    matches => [ ... ],  # Array of match results
    error   => '...'     # If a compile or runtime error occurred
  }

Each match contains:
  {
    full   => 'match text',
    pos    => [start, end],
    groups => [
      { text => '...', start => ..., end => ... },
      ...
    ]
  }

=back

=cut

sub match {
    my ($self, $test_str, $pattern, $flags) = @_;
    $flags ||= '';

    return { error => "Test string is undefined" } unless defined $test_str;
    return { error => "Pattern is undefined" }    unless defined $pattern;

    # Build regex using (?flags:pattern) syntax for runtime-safe compilation
    my $regex_str = "(?$flags:$pattern)";
    my $regex;

    {
        local $@;
        eval { $regex = qr/$regex_str/ };
        return { error => "Invalid regex: $@" } if $@;
    }

    my @results;
    pos($test_str) = 0;

    if ($flags =~ /g/) {
        while ($test_str =~ /$regex/g) {
            push @results, _capture_match($test_str);
        }
    } else {
        if ($test_str =~ /$regex/) {
            push @results, _capture_match($test_str);
        }
    }

    return { matches => \@results };
}

=head2 _capture_match

Internal helper to extract a single match and its capture group positions.

=cut

sub _capture_match {
    my ($str) = @_;

    local $@;
    my %match_data;

    $match_data{full} = $&;
    $match_data{pos}  = [ $-[0], $+[0] ];

    my @groups;
    for my $i (1 .. $#+) {
        my $val = eval "\$$i";
        push @groups, {
            text  => defined($val) ? $val : '',
            start => $-[$i],
            end   => $+[$i],
        };
    }

    $match_data{groups} = \@groups;
    return \%match_data;
}

1;

=head1 AUTHOR

Willie Bonner Jr.

=head1 LICENSE

MIT License

=cut

# This module provides methods to match strings against regex patterns,
# capturing full matches and their groups, while handling flags like 'g', 'i', and 'm'.
# It returns structured results, including error messages for invalid regex patterns.


1;  # End of Sigil::Matcher
