package Sigil::UI;

use strict;
use warnings;
use Term::ReadLine;

sub new {
    my ($class) = @_;
    return bless {
        color        => 1,     # Color output enabled by default
        last_session => undef,
        term         => Term::ReadLine->new('sigil'),
    }, $class;
}

sub init {
    my ($self) = @_;
    $self->{term}->Attribs->{completion_entry_function} = $self->{term}->Attribs->{list_completion_function};
}

sub finish {
    my ($self) = @_;
    print "\n";
}

sub prompt {
    my ($self, $msg) = @_;
    my $input = $self->{term}->readline($msg);
    return $input;
}

sub toggle_color {
    my ($self) = @_;
    $self->{color} = !$self->{color};
}

sub set_last_session {
    my ($self, $session) = @_;
    $self->{last_session} = { %$session };
}

sub get_last_session {
    my ($self) = @_;
    return $self->{last_session};
}

sub display_matches {
    my ($self, $result) = @_;

    if (exists $result->{error}) {
        print $self->_c("❌ Error: $result->{error}", 'red'), "\n";
        return;
    }

    my $matches = $result->{matches};
    unless (@$matches) {
        print $self->_c("⚠️ No matches found.\n", 'yellow');
        return;
    }

    my $m_idx = 0;
    for my $match (@$matches) {
        $m_idx++;
        my ($start, $end) = @{ $match->{pos} };
        print $self->_c("[$m_idx] ", 'green'),
              $self->_c($match->{full}, 'bold'),
              " [$start..$end]\n";

        my $g_idx = 0;
        for my $group (@{ $match->{groups} }) {
            $g_idx++;
            my $label = sprintf("    (%d)", $g_idx);
            my $range = sprintf("[%d..%d]", $group->{start}, $group->{end});
            print $self->_c($label, 'cyan'),
                  " ",
                  $self->_c($group->{text}, 'underline'),
                  " $range\n";
        }
    }

    print $self->_c("✔ ", 'green'), scalar(@$matches), " full match(es)\n";
}

# Internal color wrapper
sub _c {
    my ($self, $text, $style) = @_;
    return $text unless $self->{color};

    my %colors = (
        red       => "\e[31m",
        green     => "\e[32m",
        yellow    => "\e[33m",
        blue      => "\e[34m",
        cyan      => "\e[36m",
        bold      => "\e[1m",
        underline => "\e[4m",
        reset     => "\e[0m",
    );

    return $colors{$style} . $text . $colors{reset};
}

1;
# This module provides a user interface for Sigil, allowing interaction via command line.
# It supports colored output, prompts for user input, and displays regex match results. 
# It also manages the last session data for easy access and manipulation.