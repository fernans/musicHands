cd bb
rem external path
"XXX-XXX-XXX (external path)" a -afzip -r output.zip *
rem external path
rem password
"XXX-XXX-XXX (external path)" output.zip -g XXX-XXX-XXX -o ../package
move /Y output.zip ../package
pause