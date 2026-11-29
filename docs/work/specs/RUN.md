grep " / " /proc/self/mountinfo | head -1 
grep -c bwrap /proc/self/mountinfo        
echo hi > /tmp/probe && echo TMP-OK && rm /tmp/probe
