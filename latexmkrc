# latexmk settings for kaobook documents.
#
# Keep this file next to your main .tex file and run
#
#     latexmk -pdf main.tex          (pdfLaTeX)
#     latexmk -pdflua main.tex       (LuaLaTeX)
#     latexmk -pdfxe main.tex        (XeLaTeX)
#
# It does two things:
#
# 1. It runs makeindex and makeglossaries for the nomenclature and the glossary,
#    which latexmk does not do by itself.
#
# 2. With pdfLaTeX, it stores the loaded packages in a format file, so that they
#    are not read again in every run. This happens only if the main file has a
#    line that says \endofdump. Everything above that line is stored, so put it
#    after the \usepackage commands and before \makeindex, \makeglossaries and
#    \makenomenclature, which open files and have to run every time. The file is
#    made again whenever something above the line changes. To turn this off,
#    comment out the \endofdump line. The PDF is the same either way.
#
#    The format is made by the mylatexformat package, which is in TeX Live.
#    XeLaTeX and LuaLaTeX cannot store OpenType fonts, and always run normally.

use strict;
use warnings;
use Digest::MD5;

our ($pdflatex, @generated_exts, $clean_ext);

#---------------------------------------------------------------------------
#  Nomenclature and glossary
#---------------------------------------------------------------------------

add_cus_dep('nlo', 'nls', 0, 'kao_nomenclature');
sub kao_nomenclature {
	return system('makeindex', "$_[0].nlo", '-s', 'nomencl.ist',
		'-o', "$_[0].nls", '-t', "$_[0].nlg");
}

add_cus_dep('glo', 'gls', 0, 'kao_glossary');
add_cus_dep('acn', 'acr', 0, 'kao_glossary');
sub kao_glossary {
	my ($base, $path) = fileparse($_[0]);
	pushd($path);
	my $return = system('makeglossaries', '-q', $base);
	popd();
	return $return;
}

push @generated_exts, 'nlo', 'nls', 'nlg', 'glo', 'gls', 'glg', 'acn', 'acr',
	'alg', 'xdy';

#---------------------------------------------------------------------------
#  Preamble stored in a format file (pdfLaTeX only)
#---------------------------------------------------------------------------

$pdflatex = 'internal kao_pdflatex %B %S %O';
$clean_ext .= ' %R-kao-preamble.*';

sub kao_pdflatex {
	my ($base, $source, @options) = @_;
	my $format = kao_format($base, $source);
	my $return = system('pdflatex', ($format ? "-fmt=$format" : ()), @options, $source);
	kao_record_dependencies($format, $base) if $format;
	return $return;
}

# latexmk learns from the .fls file which files were read, and does not see the
# ones that are in the format. Add them, or else it would not run again after a
# change to only a .sty file.
sub kao_record_dependencies {
	my ($format, $base) = @_;
	my $fls = ($main::aux_dir1 // '') . "$base.fls";
	return unless -e $fls;
	open(my $in, '<', "$format.dep") or return;
	open(my $out, '>>', $fls) or return;
	<$in>; # The first line is the digest
	while (<$in>) {
		print $out "INPUT $1\n" if /^\d+ \d+ (.+?)\r?\n?$/;
	}
	close $out;
}

# The part of the main file that is stored, or undef if there is no \endofdump
sub kao_preamble {
	my ($source) = @_;
	open(my $in, '<', $source) or return undef;
	my $text = '';
	while (my $line = <$in>) {
		return $text if $line =~ /^\s*\\endofdump\b/;
		last if $line =~ /^[^%]*\\begin\s*\{document\}/;
		$text .= $line;
	}
	return undef;
}

# Return the name of an up-to-date format file, making it first if needed
sub kao_format {
	my ($base, $source) = @_;
	my $preamble = kao_preamble($source);
	return undef unless defined $preamble;

	my $format = "$base-kao-preamble";
	my $digest = Digest::MD5::md5_hex($preamble);
	return $format if -e "$format.fmt" && kao_is_current("$format.dep", $digest);

	print "kaobook: storing the preamble of $source in $format.fmt\n";
	unlink "$format.fmt", "$format.dep";
	my $failed = system("pdflatex -ini -recorder -interaction=nonstopmode"
		. " -halt-on-error -jobname=\"$format\" \"&pdflatex\""
		. " mylatexformat.ltx \"$source\" > \"$format.out\" 2>&1");
	unlink "$format.out";
	if ($failed || !-e "$format.fmt") {
		warn "kaobook: could not store the preamble (see $format.log),"
			. " running pdflatex normally\n";
		unlink "$format.fmt";
		return undef;
	}
	kao_write_dependencies($format, $source, $digest);
	return $format;
}

# Every file that was read for the format, with its size and time. The main file
# is left out: it changes all the time, and only its preamble matters.
sub kao_write_dependencies {
	my ($format, $source, $digest) = @_;
	my %seen;
	open(my $fls, '<', "$format.fls") or return;
	open(my $out, '>', "$format.dep") or return;
	print $out "$digest\n";
	while (<$fls>) {
		next unless /^INPUT (.+?)\r?\n?$/;
		my $file = $1;
		(my $plain = $file) =~ s{^\./}{};
		next if $seen{$file}++ || $plain eq $source || !-f $file;
		my @info = stat($file);
		print $out $info[7], " ", int($info[9]), " $file\n";
	}
	close $out;
}

sub kao_is_current {
	my ($dependencies, $digest) = @_;
	open(my $in, '<', $dependencies) or return 0;
	chomp(my $stored = <$in> // '');
	return 0 if $stored ne $digest;
	while (<$in>) {
		my ($size, $time, $file) = /^(\d+) (\d+) (.+?)\r?\n?$/ or return 0;
		my @info = stat($file) or return 0;
		return 0 if $info[7] != $size || int($info[9]) != $time;
	}
	return 1;
}
