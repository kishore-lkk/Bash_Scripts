#!/bin/bash

url=$1

if [[ ! -d "$url" ]];then
	mkdir $url
fi

if [[ ! -d "$url/recon" ]];then
	mkdir $url/recon
fi

if [[ ! -d "$url/gowitness" ]];then
	mkdir $url/gowitness
fi

if [[ ! -d "$url/scan" ]];then
	mkdir $url/scan
fi

if [[ ! -d "$url/possible_subdomain_takeover" ]];then
	mkdir $url/possible_subdomain_takeover
fi

echo '[+] Enumerating subdomains'
subfinder -d $url -silent >> $url/recon/all_subdomains.txt

echo '[+] Enumerating resolved domains'
cat $url/recon/all_subdomains.txt | dnsx -silent >> $url/recon/resolved_domains.txt

echo '[+] Finding active domains'
cat $url/recon/resolved_domains.txt | httpx -ip -td -cdn -server -status-code -tls-grab -follow-host-redirects -title -location -timeout 10 -retries 1 >> $url/recon/active_domains.txt

echo '[+] Performing nmap on all the active domains'
cat $url/recon/active_domains.txt | sed -E 's#^https?://##; s/[[:space:]].*$//' | sort -u > $url/scan/nmap_host.txt
nmap -iL $url/scan/nmap_host.txt -T4 -Pn -sS -oA $url/scan/initial_scan


#Add Katana -> uro 
#Add subdomain takeover - subdomainator with altex
#Add waymore -> uro -> unfurl -> httpx or dnsx -> manual analysis
#Add Nuclei
#Add gowitness

