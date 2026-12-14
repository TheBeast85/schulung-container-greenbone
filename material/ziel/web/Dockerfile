# ABSICHTLICH VERALTETES SCHULUNGSZIEL – NUR IM ISOLIERTEN LABORNETZ BETREIBEN!
# Apache httpd 2.4.49 enthält bekannte Schwachstellen (u. a. CVE-2021-41773, CVE-2021-42013).
# Greenbone erkennt die Version und meldet die zugehörigen CVEs.
ARG HTTPD_VERSION=2.4.49
FROM docker.io/library/httpd:${HTTPD_VERSION}

LABEL kurs.rolle="scan-ziel" kurs.warnung="absichtlich veraltet"

# Fehlkonfiguration: Server verrät exakte Version (Information Disclosure, eigener Befund im Scan)
# Behebung an Tag 7: SERVER_TOKENS=Prod, SERVER_SIGNATURE=Off
ARG SERVER_TOKENS=Full
ARG SERVER_SIGNATURE=On
RUN echo "ServerTokens ${SERVER_TOKENS}"       >> /usr/local/apache2/conf/httpd.conf \
 && echo "ServerSignature ${SERVER_SIGNATURE}" >> /usr/local/apache2/conf/httpd.conf

COPY index.html /usr/local/apache2/htdocs/index.html
