use v5.12.0;
use warnings;

use Test::More tests => 12;

# https://github.com/rjbs/Email-Simple/issues/31
# A message that starts with a blank line has no headers at all, and its body
# used to be lost.

use_ok('Email::Simple');

my $mail = Email::Simple->new("\nBODY\n");
isa_ok($mail, 'Email::Simple');
is($mail->body, "BODY\n", 'a message starting with a line break keeps its body');

# the same, with CRLF line endings
my $crlf = Email::Simple->new("\r\nBODY\r\n");
isa_ok($crlf, 'Email::Simple');
is($crlf->body, "BODY\r\n", 'CRLF line break is also recognised as the terminator');

# a lone CR
my $cr = Email::Simple->new("\rBODY\r");
isa_ok($cr, 'Email::Simple');
is($cr->body, "BODY\r", 'a lone CR is also recognised as the terminator');

# unchanged behaviour, so that this fix cannot be a regression in disguise
is(Email::Simple->new("\n\nBODY\n")->body, "BODY\n",
   'a blank line still separates an empty header section from the body');
is(Email::Simple->new("BODY\n")->body, '',
   'a message with no leading break still has no body (issue #30 is about that)');
is(Email::Simple->new("Subject: x\nBODY\n")->body, '',
   'a header with no blank line after it is unchanged');
is(Email::Simple->new("")->body, '',
   'the empty message is unchanged');

# and the header section really is empty rather than having swallowed the body
my @names = $mail->header_obj->header_names;
is(scalar(@names), 0, 'a message starting with a break has no header fields');
