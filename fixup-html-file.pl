#!/usr/bin/perl

# This is hackish, but I can't figure out how to modify the html output otherwise

my ($arg) = @ARGV;

$didaddbuttons = 0;
$didmathjaxconfig = 0;
$didheadstyleadd = 0;
$didprintwarn = 0;
$isindex = 0;

while($line = <STDIN>)
{
	# no longer needed
	# $line =~ s{<span[^>]*><button id="light-dark-button".*</button></span>}{};

	if ($line =~ m/<title>[A-Za-z ]*Index<\/title>/) {
	  	$isindex = 1;
	}
	# This is the redirect page, do not do anything to it
	if ($line =~ m/<meta http-equiv.*refresh.*0; URL=.*>/) {
		print $line;
		while($line = <STDIN>) {
			print $line;
		}
	 	exit 0;
	}
	if ($line =~ m/<\/header>.*ptx-navbar/) {
		print "<div class=\"custom-format-links\">\n";
  		print "<a class=\"custom-format-btn\" href=\"../diffyqs.pdf\" target=\"_blank\" rel=\"noopener\" title=\"PDF Version\">PDF</a>\n";
  		print "<a class=\"custom-format-btn\" href=\"https://www.amazon.com/dp/1706230230\" target=\"_blank\" rel=\"noopener\" title=\"Buy Paperback\">Paperback</a>\n";
		print "</div>\n";
		$didaddbuttons ++;
	}
	# old style buttons
	#if ($line =~ m/<a class="index-button.*title="Index"/) {
	#	# Add extra buttons
	#
	#	$extra = "<a class=\"index-button button\" href=\"..\" title=\"Book Home\"><span class=\"name\">Home</span></a>\n";
	#
	#	$extra .= "<a class=\"index-button button\" href=\"../diffyqs.pdf\" title=\"PDF Version\"><span class=\"name\">PDF</span></a>\n";
	#
	#	$extra .= "<a class=\"index-button button\" href=\"https://www.amazon.com/dp/1706230230\" title=\"Buy Paperback\"><span class=\"name\">Paperback</span></a>\n";
	#
	#	if (not ($line =~ s/<div class="ptx-search-box"/$extra<div class="ptx-search-box"/)) {
	#		print STDERR "ERROR: Can't add extra buttons!";
	#		exit 1;
	#	}
	#	$didaddbuttons ++;
	#}
	if ($line =~ m/<\/script><script.*mathjax\@4\/tex-mml-chtml/) {
		#avoid inline math wrapping, it does awful things
		print "window.MathJax = window.MathJax || {};\n";
  		print "window.MathJax.output = window.MathJax.output || {};\n";
		# it will get scrdolled anyway by our css
  		print "window.MathJax.output.displayOverflow = 'overflow';\n";
  		print "window.MathJax.output.linebreaks = { inline: false };\n";
		$didmathjaxconfig ++;
	}
	if ($line =~ m/<\/head>/) {
		print "<style>\n";
		# Not really critical, avoids flashing some LaTeX code on initial load, as external .css files get loaded slowly
		print " .hidden-content { display:none; }\n";
		# This is for the print PDF warning below
		print " .print-pdf-warning { display:none; }\n";
		print " \@media print { .print-pdf-warning { display:inline; } }\n";
		print "</style>\n";
		$didheadstyleadd ++;
	}
	if ($line =~ m/<\/body>/) {
		print "<p class=\"print-pdf-warning\">\n";
		print " <em>For a higher quality printout use the PDF version: <tt>https://www.jirka.org/diffyqs/diffyqs.pdf</tt> or <tt>https://jirilebl.github.io/diffyqs/diffyqs.pdf</tt></em>\n";
		print "</p>\n";
		$didprintwarn ++;
	}
	# no longer there
	#$line =~ s/>Authored in PreTeXt</>Created with PreTeXt</;
	
	# In case chtml is broken again
	# Possibly not correct with move to mathjax 4, so fix before using
	#$line =~ s/^  chtml: {/  svg: {/;
	#$line =~ s/tex-chtml[.]js/tex-svg.js/;

	#print line
	print $line;
}

if (($isindex == 0 && $didaddbuttons != 1) ||
    $didmathjaxconfig != 1 ||
    $didheadstyleadd != 1 ||
    $didprintwarn != 1) {
    print STDERR "ERROR: did not add something!";
    exit 1;
}
