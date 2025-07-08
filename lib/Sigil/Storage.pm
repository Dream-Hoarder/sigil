package Sigil::Storage;

use strict;
use warnings;
use JSON::PP;
use Digest::SHA qw(sha1_hex);
use File::Spec;
use File::Basename;
use POSIX qw(strftime);

our $VERSION = '1.0';

sub new {
    my ($class, %args) = @_;
    my $self = {
        save_dir => $args{save_dir} || '.',
    };
    bless $self, $class;

    unless (-d $self->{save_dir}) {
        mkdir $self->{save_dir} or die "Failed to create save directory: $!";
    }

    return $self;
}

sub save_session {
    my ($self, $session) = @_;
    return unless ref $session eq 'HASH';

    # Construct session metadata
    my $now = strftime('%Y-%m-%d %H:%M:%S', localtime);
    my $id  = sha1_hex(join('|', $session->{pattern} // '', $session->{test_str} // '', $session->{flags} // ''));

    my $data = {
        version   => $VERSION,
        timestamp => $now,
        id        => $id,
        test_str  => $session->{test_str},
        pattern   => $session->{pattern},
        flags     => $session->{flags} || '',
    };

    my $filename = "session_" . substr($id, 0, 8) . ".json";
    my $filepath = File::Spec->catfile($self->{save_dir}, $filename);

    open my $fh, '>', $filepath or die "Failed to open $filepath for writing: $!";
    print $fh encode_json($data);
    close $fh;

    return $filename;
}

sub load_session {
    my ($self, $filepath) = @_;
    return unless -f $filepath;

    open my $fh, '<', $filepath or die "Failed to open $filepath: $!";
    local $/;
    my $json = <$fh>;
    close $fh;

    my $data = decode_json($json);
    return {
        test_str => $data->{test_str},
        pattern  => $data->{pattern},
        flags    => $data->{flags} || '',
    };
}

1;  # End of Sigil::Storage
# This module provides methods to save and load session data in JSON format.
# It allows saving test strings, regex patterns, and flags to a file, and loading them back for later use.