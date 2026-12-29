use v5.12.0;
use warnings;

use Test::More;
use Email::Simple;

is(Email::Simple->new('')->crlf, "\n", 'empty message defaults to LF');

for my $prior ('captured text', "\r\n", '0') {
  for my $message ('', 'Subject: Example') {
    $prior =~ /\A(.*)\z/s;
    my $email = Email::Simple->new($message);
    my $capture = $1;
    is $email->crlf, "\n", 'newline-free message defaults to LF';
    is $email->body, '', 'no body introduced';
    is $capture, $prior, 'caller capture preserved';
    is $email->as_string, "\n", 'serialization uses default LF'
      unless length $message;
  }
}

for my $newline ("\n", "\r\n", "\r", "\n\r") {
  for my $body ('', 'Body') {
    'caller' =~ /(caller)/;
    my $text = 'Subject: Example' . $newline;
    $text .= $newline . $body if length $body;
    my $email = Email::Simple->new($text);
    is $email->crlf, $newline, 'actual newline takes precedence';
    is $email->header('Subject'), 'Example', 'header preserved';
    is $email->body, $body, 'body preserved';
    is $email->as_string, 'Subject: Example' . ($newline x 2) . $body,
      'serialization preserves actual newline';
  }
}

done_testing;
