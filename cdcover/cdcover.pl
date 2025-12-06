#!/usr/bin/perl
use CGI qw/:standard/;
use strict;
use warnings;

my $css=<<END;
body {
	margin: 36px;
	font-family: Arial, sans-serif; 
	font-size:13.4px;
}

hr {
	background-color: black;
	height: 2px;
}

h1 {
	font-size: 20px;
}

p {
	text-align: justify;
}
END

my $error = "";

my ($sec,$min,$hour,$mday,$mon,$year,
          $wday,$yday,$isdst) = localtime time;

$year += 1900;
$mon += 1;

my $hostname = `hostname`;

my %release_names = ('3.0r0' => 'Woody',
					 '3.0r1' => 'Woody',
					 '3.0r2' => 'Woody',
					 '3.0r3' => 'Woody',
					 '3.0r4' => 'Woody',
					 '3.0r5' => 'Woody',
					 '3.0r6' => 'Woody',
					 '3.1' => 'Sarge',
					 '3.1r0' => 'Sarge',
					 '3.1r0a' => 'Sarge',
					 '3.1r1' => 'Sarge',
					 '3.1r1a' => 'Sarge',
					 '3.1r2' => 'Sarge',
					 '3.1r3' => 'Sarge',
					 '3.1r4' => 'Sarge',
					 '3.1r5' => 'Sarge',
					 '3.1r6' => 'Sarge',
					 '3.1r7' => 'Sarge',
					 '4.0' => 'Etch',
					 '4.0r1' => 'Etch',
					 '4.0r2' => 'Etch',
					 '4.0r3' => 'Etch',
					 '4.0r4' => 'Etch');

my @arches = ('source', 'i386', 'alpha', 'm68k', 'sparc', 'powerpc', 'arm', 
	'hurd-i386', 'mips', 'mipsel', 'sh', 'ia64', 'hppa', 's390', 'amd64', 'amd64/i386/powerpc', 'amd64/i386/powerpc/source');

@arches = sort @arches;

my $xpos = 105.0;
my $ypos = 73.0;

if (param('ok')) {
	my $log;
	open($log, ">> /var/log/apache2/debian.semistable.com/types.log");
	print $log param('file_type'), "\t", 
			param('output_type'), "\t",
			param('release'), "\t",
			param('cd'), "\t",
			param('printer_type'), "\t",
			"$mday.$mon.$year", "\n";
	close $log;
	# check the parameters, if they are ok generate the result, otherwise 
	# create error messages
	 
	# XXX check the date
	# append errors like this: $error = li("testing");
	unless ($error) {
		# fix release codename based on version number
		if (exists $release_names{param('release')}) {
			param('codename', $release_names{param('release')});
		}
		elsif (param('release') eq 'unstable') {
			param('codename', "");
		}
		# append snapshot if necessary
		if (param('release') eq 'testing') {
			param('set_type', param('set_type')." Snapshot");
		}
		elsif (param('release') eq 'unstable') {
			param('set_type', param('set_type')." Snapshot");
		}
		# calculate position
		if (param('label') eq 'Upper') {
			$ypos = $ypos + 146;
		}	
		param('offset_x', ($xpos + param('offset_x')) / 10.0);
		param('offset_y', ($ypos - param('offset_y')) / 10.0);
		# create the result
		my $cmdline = "./cdlabelgen ";
		if (param('draw_cross') eq 'No') {
			$cmdline .= " --no-draw-cross ";
		}
		if (param('printer_type') eq 'Color') {
			$cmdline .= "-e openlogo-nd.eps -E openlogo.eps "
		}
		else {
			$cmdline .= "-e openlogo-nd-bw.eps -E openlogo-bw.eps "
		}
		$cmdline .= "-c \"".param('operating_system')." ".
			param('release')."\" ";
		$cmdline .= "-s \"";
		if (param('release') ne 'unstable') {
			$cmdline .= "\\\"".param('codename')."\\\" ";
		}
		$cmdline .= param('set_type')." ".param('arch')."\" ";
		if ((param('release') eq 'unstable') or
			(param('release') eq 'testing')) {
			$cmdline .= "-d \"".
				param('year')."-".param('month')."-".param('day')."\" ";
		}
		else {
			$cmdline .= "-D ";
		}
		$cmdline .= "--cd-in-set \"".param('cd')."\" ";
		if (param('output_type') eq 'Slim CD Cover') {
			$cmdline .= "-m ";
		}
		elsif (param('output_type') eq 'CD Envelope') {
			$cmdline .= "-M ";
		}
		elsif (param('output_type') eq 'DVD Inlay') {
			$cmdline .= "--create-dvd-inside ";
		}
		elsif (param('output_type') eq 'DVD Cover') {
			$cmdline .= "--create-dvd-outside ";
		}
		elsif (param('output_type') eq 'Slim DVD Cover') {
			$cmdline .= "--create-dvd-outside -m ";
		}
		$cmdline .= "--centerx=\"".param('offset_x')."\" --centery=\"".
			param('offset_y')."\" ";
		if (param('output_type') eq 'CD Envelope') {
			$cmdline .= "-S 2.5,-0.65,0.4 -T 0.75,-0.4,0.4 -b -t ";
		}
		elsif (param('output_type') eq 'DVD Inlay') {
			$cmdline .= "-S 2.5,-0.95,1.4 -T 0.75,-0.4,0.4 -b -t ";
		}
		elsif (param('output_type') eq 'DVD Cover') {
			$cmdline .= "-S 2.5,-0.95,1.4 -T 0.75,-0.4,0.4 -b -t ";
		}
		elsif (param('output_type') eq 'Slim DVD Cover') {
			$cmdline .= "-S 2.5,-0.95,1.4 -T 0.75,-0.4,0.4 -b -t ";
		}
		else {
			$cmdline .= "-S 2.5,-0.65,0.4 -T 0.75,-0.1,0.1 -b -t ";
		}
		if (param('output_type') eq 'CD/DVD Label') {
			$cmdline .= "cdlabel.ps ";
			if (param('file_type') eq 'PDF') {
				$cmdline .= " | ps2pdf - -";
				print header(-type=>'application/pdf',
						-attachment=>'cdlabel.pdf');
			}
			else {
				print header(-type=>'application/postscript',
						-attachment=>'cdlabel.ps');
			}
		}
		else {
			$cmdline .= "cdcover.ps ";
			if (param('file_type') eq 'PDF') {
				$cmdline .= " | ps2pdf - -";
				print header(-type=>'application/pdf',
						-attachment=>'cdcover.pdf');
			}
			else {
				print header(-type=>'application/postscript',
						-attachment=>'cdcover.ps');
			}
		}
		my $result = `$cmdline`;
		my $file;
		open($file, ">>/tmp/cmdline.log");
		print $file "$cmdline\n";
		close($file);
		print $result;
		exit;
	}
}

print header(), start_html(-title=>'Debian Media Cover/Label Generator',
                  -style=>{-code=>$css}), 
				  h1(
				  img {src=>"openlogo-nd-50.png",  align=>"left"}, 
				  "&nbsp;&nbsp;Debian Media Cover/Label Generator"),
				  "<hr noshade><br clear=\"all\">",
"This page will allow you to generate covers and labels for your Debian ".
"media sets easily and with a common look. You just need to fill out the ".
"fields below, if anything is missing, if you have problems or suggestions ".
"don't hesitate to contact ".a({-href=>'mailto:robertle@semistable.com'}, 
'Robert Lemmen &lt;robertle@semistable.com&gt;'). ".", p;

print "Since I started with Debian's official open use logo, my artwork ".
  "inherits: copyright 1999 by Software in the Public Interest. It is also ".
  "copyright 2004 by Robert Lemmen. You may use, copy, modify and ".
  "redistribute it in accordance with the terms of the Debian Open Use Logo ".
  "License. (This essentially means you can use it freely, even for ".
  "commercial purposes).", p;  

print "If you need the code for this for whatever reason, it's ".a({href=>
  'cdcover.tar.gz'}, "here"), ". It's mainly ripped from cdlabelgen, and ".
  "(like it) licensed under the GPLv2. In the moment it's pretty messy and ".
  "undocumented (which will improve, i promise!), so you might want to drop ".
  "me a line for some hints. Please note that if you want to create special ".
  "CDs that can't be created with this script for whatever reason, it might ".
  "be an option to generate the closest postscript output possible and then ".
  "edit it by hand, most of the options/text can be changed quite easily.", p;


if ($error) {
print font({-color=>'red'}, 'There are problems with your input, please correct
them and try again:'. ul($error)), p;
}
print startform("post", url(-relative=>1));
print table({-cellspacing=>"3", -cellpadding=>2},
	Tr([
		th({-colspan=>3, -align=>"left", -valign=>"top"}, "General options affecting the output:"),
#		th({-bgcolor=>"#DDDDDD", -align=>"left", -valign=>"top"},"Paper Size:").
#			td({-valign=>"top"}, popup_menu(-style=>'width: 100%', 
#							-name=>'paper_size',
#							length=>"24",
#						    -values=>['A4'],
#		                    -default=>'A4')).
#			td({-valign=>"top"}, "Currently only A4 is supported, Letter is on it's way"),
		th({-bgcolor=>"#DDDDDD", -align=>"left", -valign=>"top"},"Printer Type:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'printer_type',
							length=>"24",
						    -values=>['Color','Grayscale'],
		                    -default=>'Color')).
			td({-valign=>"top"}, "For enhanced contrast select \"Grayscale\" if you are not ".
			"planning to print on a color printer"),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"File Type:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'file_type',
						    -values=>['Postscript', 'PDF'],
		                    -default=>'PDF')).
			td({-valign=>"top"}, "Postscript available too, make sure you don't apply any scaling when printing."),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Output Type:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'output_type',
						    -values=>['Normal CD Cover', 'Slim CD Cover', 
							'CD Envelope', 'DVD Inlay', 'DVD Cover', 'Slim DVD Cover', 'CD/DVD Label'],
		                    -default=>'Normal CD Cover')).
			td(""),
		th({-colspan=>3, align=>"left", -valign=>"top"}, "How to label the Volume:"),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Operating System:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'operating_system',
						    -values=>['Debian GNU/Linux', 'Debian GNU/Hurd'],
		                    -default=>'Debian GNU/Linux')),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Release:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'release',
						    -values=>['3.0r6', '3.1r0a', '3.1r5', '3.1r6', '3.1r7', '4.0', '4.0r1', '4.0r2', '4.0r3', '4.0r4', 'testing', 'unstable'],
		                    -default=>'4.0r4')),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Testing Codename:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'codename',
						    -values=>['Sarge', 'Etch', 'Lenny'],
		                    -default=>'Lenny')).
			td({-valign=>"top"}, "This is only used if you selected \"testing\" above"),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Set Type:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'set_type',
						    -values=>['Official', 'Unofficial'],
		                    -default=>'Official')).
			td("You are allowed to use the <i>Official</i> designation only ".
			"on CDs of which the image has a checksum that matches the one ".
			"from the jigdo files of the official release. Any CD that has ".
			"no matching checksum (e.g. your own creations) must be clearly ".
			"labelled as <i>Unofficial</i>"),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Architecture:").
			td({-valign=>"top"}, popup_menu(-style=>'width: 100%',
							-name=>'arch',
						    -values=>[@arches],
		                    -default=>'i386')),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"CD:").
			td({-valign=>"top"}, textfield(-style=>'width: 100%',
							-name=>'cd',
				            -default=>'Binary-1',
							-size=>'22',
							-maxlength=>40)).
			td('Other popular options are "Source-X", "netinst", "Live"...'),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top", -nowrap=>"yes"},"Date (YYYY-MM-DD):").
			td({-valign=>"top", -nowrap=>"yes"}, popup_menu(
							-name=>'year',
						    -values=>[(2003..2008)],
		                    -default=>"$year")." - ".
			popup_menu(
							-name=>'month',
						    -values=>[(1..12)],
		                    -default=>$mon)." - ".
			popup_menu(
							-name=>'day',
						    -values=>[(1..31)],
		                    -default=>$mday)).
			td("This is only used if you selected \"testing\" or \"unstable\"".
			" as the release above"),
		th({-colspan=>3, align=>"left", -valign=>"top"}, "Label-specific ".
		"options:"),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Label:").
			td({-valign=>"top", -nowrap=>"yes"}, 
				popup_menu(-style=>'width: 100%',
							-name=>'label',
						    -values=>['Upper', 'Lower'],
		                    -default=>'Upper')),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Center marks:").
			td({-valign=>"top", -nowrap=>"yes"}, 
				popup_menu(-style=>'width: 100%',
							-name=>'draw_cross',
						    -values=>['Yes', 'No'],
		                    -default=>'Yes'), td('Set to "No" if you are printing directly on the discs and your printer will print the center marks onto the tray otherwise')),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Offset X [mm]:").
			td({-valign=>"top"}, textfield(-style=>'width: 100%',
							-name=>'offset_x',
		                    -default=>'0'), td('mm')),
		th({-bgcolor=>"#DDDDDD", align=>"left", -valign=>"top"},"Offset Y [mm]:").
			td({-valign=>"top"}, textfield(-style=>'width: 100%',
							-name=>'offset_y',
		                    -default=>'0'), td('mm')),
		td([""," "]),
		td(["",submit(-style=>'width: 100%',
						-name=>'ok',
				        -value=>'Ok')]).
		td({-valign=>"top"}, "Don't forget to give me some <a href=\"mailto:robertle\@semistable.com\">feedback</a> on how to improve this service, especially if you are using the labels!"),
	]));
print endform;
print end_html;
