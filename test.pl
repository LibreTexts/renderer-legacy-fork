#!/usr/bin/env perl

use strict;
use warnings;


use lib "$ENV{'LAMBDA_TASK_ROOT'}/extra/lib/perl5";
use Mojo::File 'curfile';
use lib 'lib';
use AWS::Lambda::PSGI;
use Mojolicious::Lite;
# use lib curfile->sibling('lib')->to_string;
use Mojolicious::Commands;

# Start command line interface for application
Mojolicious::Commands->start_app('RenderApp');

BEGIN{$INC{'AWS/Lambda/Quick.pm'}=1} use AWS::Lambda::Quick (
    name        => 'mojo',
    extra_files => [ 'extra' ],
    timeout     => 10,
);

my $psgi_app = app->start('psgi');
sub handler { return AWS::Lambda::PSGI->wrap( $psgi_app )->( @_ ); }

app->hook(before_dispatch => sub {
    my $c = shift;
    shift @{$c->req->url->base->path->trailing_slash(0)};
    shift @{$c->req->url->path->leading_slash(0)};
});

#   path         template    route name
# get '/'       => 'index'  => 'main-page';
# get '/random' => 'random' => 'merry-christmas-page';
get '/' => sub {
  my $c = shift;
  $c->render('index');
};
get '/random' => sub {
  my $c = shift;
  $c->render('random');
};

1;

# data actually located in /templates directory
__DATA__

@@ index.html.ep

<html>
<body>
<p>Hello, World</p>
<p><%= link_to 'Say Merry Christmas' => 'random' %></p>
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