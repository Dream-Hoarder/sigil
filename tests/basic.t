use strict;
use warnings;
use Test::More tests => 12;

use FindBin;
use lib "$FindBin::Bin/../lib";

use Sigil::Matcher;
use Sigil::Storage;
use Sigil::UI;

# Matcher tests
my $matcher = Sigil::Matcher->new();

# 1. Simple match without flags
my $res = $matcher->match("hello world", "world");
ok(!$res->{error}, "No error on simple match");
is(scalar(@{$res->{matches}}), 1, "One match found");
is($res->{matches}[0]{full}, "world", "Match text is 'world'");

# 2. Match with /i flag (case-insensitive)
$res = $matcher->match("Hello World", "world", "i");
ok(!$res->{error}, "No error on case-insensitive match");
is(scalar(@{$res->{matches}}), 1, "One match found case-insensitive");
is($res->{matches}[0]{full}, "World", "Match text is 'World'");

# Storage tests
my $storage = Sigil::Storage->new(save_dir => "$FindBin::Bin/../examples");

my %session = (
    test_str => "Test string",
    pattern  => "Test",
    flags    => "i",
);

# 3. Save session returns filename
my $file = $storage->save_session(\%session);
ok(defined $file && $file =~ /\.json$/, "Save session returns JSON filename");

# 4. Load session returns expected data
my $loaded = $storage->load_session("$FindBin::Bin/../examples/$file");
is($loaded->{test_str}, $session{test_str}, "Loaded test_str matches saved");
is($loaded->{pattern}, $session{pattern}, "Loaded pattern matches saved");
is($loaded->{flags}, $session{flags}, "Loaded flags matches saved");

# UI tests
my $ui = Sigil::UI->new();

# 5. Color toggle flips color flag
my $initial = $ui->{color};
$ui->toggle_color();
ok($ui->{color} != $initial, "Color toggled");

# 6. set_last_session/get_last_session consistency
$ui->set_last_session(\%session);
my $last = $ui->get_last_session();
is_deeply($last, \%session, "Last session getter/setter consistent");

done_testing();
