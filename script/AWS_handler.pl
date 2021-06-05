#!/usr/bin/perl

use strict;
use warnings;

use AWS::Lambda::Quick (
  name        => 'mojo',
  extra_files => [ 'extra' ],
  timeout     => 10,
);

use lib "$ENV{'LAMBDA_TASK_ROOT'}/extra/lib/perl5";

use AWS::Lambda::PSGI;
use Mojolicious::Lite;

my $psgi_app = app->start('psgi');
sub handler { return AWS::Lambda::PSGI->wrap( $psgi_app )->( @_ ); }

app->hook(before_dispatch => sub {
  my $c = shift;
  shift @{$c->req->url->base->path->trailing_slash(1)};
  shift @{$c->req->url->path->leading_slash(0)};
});

#   path         template    route name
get '/'       => 'index'  => 'main-page';
get '/random' => 'random' => 'merry-christmas-page';

1;

__DATA__

@@ index.html.ep

<html>
<body>
<p>Hello, World</p>
<p><%= link_to 'Say Merry Christmas' => 'merry-christmas-page' %></p>
</body>
</html>

@@ random.html.ep

<html>
<body>
% my @options = (
%     "Merry Christmas",
%     "Happy Holidays",
%     "Bon Noel",
%     "Feliz Navidad",
% );
%= $options[ rand @options ];   # render a random @option
</body>
</html>
