use v5.12.0;
use warnings;
use Test::More;

use Email::MIME::ContentType;

# Parse a Content-Disposition, then check the attributes we got and the
# warnings given, which are matched against a list of regexes.
sub attributes_and_warnings_are {
  my ($cd, $want_attributes, $want_warnings, $desc) = @_;

  my @warnings;
  my $parsed = do {
    local $SIG{__WARN__} = sub { push @warnings, $_[0] };
    parse_content_disposition($cd);
  };

  subtest $desc => sub {
    is_deeply($parsed->{attributes}, $want_attributes, "attributes");
    is(@warnings, @$want_warnings, "number of warnings")
      or diag explain \@warnings;
    like($warnings[$_], $want_warnings->[$_], "warning $_")
      for grep { $_ < @warnings } 0 .. $#$want_warnings;
  };
}

# An empty section is the empty string.  (An empty value followed by a
# semicolon is invalid, and gets a warning of its own.)
attributes_and_warnings_are(
  'attachment; filename*0=',
  { filename => '' },
  [],
  "one empty section",
);

attributes_and_warnings_are(
  'attachment; filename*0=a; filename*1=; filename*2=b',
  { filename => 'ab' },
  [ qr/Unquoted ';' not allowed/ ],
  "an empty section between others",
);

done_testing;
