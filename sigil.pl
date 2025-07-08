#!/usr/bin/env perl
use strict;
use warnings;

use FindBin;
use lib "$FindBin::Bin/lib";

use Sigil::UI;
use Sigil::Matcher;
use Sigil::Storage;

# Init modules
my $ui      = Sigil::UI->new();
my $matcher = Sigil::Matcher->new();
my $storage = Sigil::Storage->new(save_dir => "$FindBin::Bin/examples");

$ui->init();

my %session;

print "\nWelcome to \e[1;35mSigil.pl\e[0m – the Perl Regex Playground!\n";
print "Type /help at any prompt for a list of commands.\n\n";

while (1) {
    my $test_str = $ui->prompt("📝 Test String > ");
    next if handle_command($test_str);
    $session{test_str} = $test_str;

    my $pattern = $ui->prompt("🔍 Pattern > ");
    next if handle_command($pattern);
    $session{pattern} = $pattern;

    my $flags = $ui->prompt("⚙️ Flags (igm) > ");
    next if handle_command($flags);
    $session{flags} = $flags || '';

    my $result = $matcher->match($session{test_str}, $session{pattern}, $session{flags});
    $ui->display_matches($result);

    if (!exists $result->{error}) {
        $ui->set_last_session(\%session);
    }
}

$ui->finish();
exit 0;

# --- Helper to handle inline commands ---
sub handle_command {
    my ($input) = @_;
    return 0 unless defined $input && $input =~ m{^/};

    if ($input =~ m{^/exit}i) {
        print "Exiting Sigil. Goodbye!\n";
        exit 0;
    }
    elsif ($input =~ m{^/help}i) {
        print "\nAvailable Commands:\n";
        print "  /help       Show this help message\n";
        print "  /exit       Quit the app\n";
        print "  /save       Save the current session\n";
        print "  /load       Load a saved session\n";
        print "  /color      Toggle color output\n";
        return 1;
    }
    elsif ($input =~ m{^/save}i) {
        my $session = $ui->get_last_session();
        if ($session) {
            my $file = $storage->save_session($session);
            print "📁 Session saved as: $file\n";
        } else {
            print "⚠️ Nothing to save yet.\n";
        }
        return 1;
    }
    elsif ($input =~ m{^/load}i) {
        my $file = $ui->prompt("📂 Filename to load from examples/: ");
        my $filepath = "$FindBin::Bin/examples/$file";
        if (-f $filepath) {
            my $loaded = eval { $storage->load_session($filepath) };
            if ($@ || !$loaded) {
                print "❌ Failed to load: $@\n";
            } else {
                print "✔️ Loaded session.\n";
                %session = %$loaded;
                $ui->set_last_session(\%session);
            }
        } else {
            print "⚠️ File not found: $file\n";
        }
        return 1;
    }
    elsif ($input =~ m{^/color}i) {
        $ui->toggle_color();
        print "🎨 Color output toggled.\n";
        return 1;
    }

    print "Unknown command: $input\n";
    return 1;
}
# --- End of helper ---