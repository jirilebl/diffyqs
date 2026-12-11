#!/bin/zsh
echo Conversion to HTML through PreTeXt.  It is still beta quality and work in
echo progress.  The diffyqs-html.xsl assumes a fixed location for the PreTeXt
echo xsl file.  You need to edit this first.
echo Do ^C to get out.
echo 
echo You should first run with --runpdft or --full to run the pdft figures.
echo
echo To rerun all figures first do \"rm "*-mbx.*" "*-tex4ht.*"\", or run
echo this script with --kill-generated.
echo 


PDFT=no

# parse parameters
while [ "$1" != "" ]; do
    case $1 in
        -h | --help)
            exit
            ;;
        --runpdft)
	    echo "OPTION (runpdft) Will run pdf_t figures"
	    PDFT=yes
            ;;
        --full)
	    echo "OPTION (full) Will run pdf_t"
	    PDFT=yes
            ;;
        --kill-generated)
	    echo "OPTION (kill-generated) Killing generated figures and exiting (not killing -mbx.svg)."
	    cd figures
	    rm *-mbx.(svg|png)
	    rm *-tex4ht.(svg|png)
	    cd ..
	    exit
	    ;;
        *)
            echo "ERROR: unknown parameter \"$1\""
            exit 1
            ;;
    esac
    shift
done


# wait for enter or ^C
echo "[Press Enter to run on Ctrl-C to bail out]"
read

if [ "$PDFT" = "yes" ] ; then
	echo
	echo RUNNING FIGURES...
	echo

	cd figures
	./figurerun.sh 192
	cd ..
fi

echo
echo RUNNING convert-to-mbx.pl ...
echo

perl convert-to-mbx.pl

echo
echo REMOVE doubled horizontal rules
echo

perl -0777 -i -pe 's:<diffyqshr/>[ \r\n]*<diffyqshr/>:<diffyqshr/>:igs' diffyqs-out.xml

#xmllint --format -o diffyqs-out2.xml diffyqs-out.xml

echo
echo MOVING OLD html, CREATING NEW html, COPYING figures/ in there
echo

if [ -e html ] ; then
	mv html html.$RANDOM$RANDOM$RANDOM
fi
mkdir html
mkdir html/external
cd html
cp -a ../figures .
rm figures/.gitignore
rm figures/*.sh
rm figures/*.pdf
rm figures/*.fig
rm figures/*.pdf_t
rm figures/figurerun*
rm figures/figure-concat*
cp ../extra.css .
cp ../logo.png .
cp ../logo.png external/

echo
echo RUNNING xsltproc
echo

xsltproc -stringparam publisher diffyqs-publisher.xml ../diffyqs-html.xsl ../diffyqs-out.xml

echo
echo Copy the _static things
echo

mkdir _static
mkdir _static/pretext
cp -a ~/pretext/js _static/pretext/
cp -a ~/pretext/css _static/pretext/
cp -a ~/pretext/fonts _static/pretext/
# this changes the background color to darker one
cat _static/pretext/css/dist/theme-default-modern.css | sed 's/23241f/121212/' > _static/pretext/css/theme.css
#cp _static/pretext/css/dist/theme-default-modern.css.map _static/pretext/css/
#cp -a ~/pretext/js_lib _static/pretext/js/lib

echo
echo FIXING UP HTML ...
echo

for n in *.html; do
	../fixup-html-file.pl < $n > tmpout
	mv tmpout $n
done

echo
echo DONE ...
echo
echo 'Perhaps now do (if you are me): cp -a html/* ~/gh/jirilebl.github.io/diffyqs/html/'
echo 'then commit, then run the updghweb.sh script'
echo 'Make sure you have run the script with --full before ...'
echo
