RESULT_FILE="curl_result.txt"

# Request headers from every target
while read -r DOMAIN; do echo "SUBDOMAIN: $DOMAIN" >> $RESULT_FILE; curl https://$DOMAIN -sIkL >> $RESULT_FILE; done < scope_domains.txt

# Filter every important header that's present
cat curl_result.txt | grep -iE "SUBDOMAIN:|x-frame-options|strict-transport-security|permissions-policy|referrer-policy|content-security-policy|x-content-type-options" | awk '{ prevLine; { if(prevLine ~ /SUBDOMAIN/ && $0 !~ /SUBDOMAIN/) print prevLine, $0} if($0 ~ /SUBDOMAIN/){prevLine = $0} }' | sed 's/SUBDOMAIN:/\nSUBDOMAIN:/g'

# works with checking hsts
#cat curl_result.txt | grep -iE "SUBDOMAIN:|x-frame-options|strict-transport-security|permissions-policy|referrer-policy|content-security-policy|x-content-type-options" | awk '{ prevLine; hsts; { if(prevLine ~ /SUBDOMAIN/ && $0 !~ /SUBDOMAIN/) print prevLine} if($0 ~ /[sS]trict-[tT]ransport/){print "has hsts"; hsts = 1;} if($0 ~ /SUBDOMAIN/){prevLine = $0; print hsts; if(hsts == 1){ print "HSTS is present"; hsts=0; }}else{ print "  ",$0 } }' | sed 's/SUBDOMAIN:/\nSUBDOMAIN:/g'
