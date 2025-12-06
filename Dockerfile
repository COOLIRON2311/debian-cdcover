FROM debian:12-slim

RUN apt-get update && apt-get install -y \
    apache2 \
    libapache2-mod-perl2 \
    libcgi-pm-perl \
    ghostscript \
    perl \
    && rm -rf /var/lib/apt/lists/*

RUN a2enmod cgi

RUN mkdir -p /usr/lib/cgi-bin

COPY cdcover/cdcover.pl  /usr/lib/cgi-bin/cdcover.pl
COPY cdcover/cdlabelgen  /usr/lib/cgi-bin/cdlabelgen

COPY cdcover/*.ps                 /usr/lib/cgi-bin/
COPY cdcover/*.eps                /usr/lib/cgi-bin/
COPY cdcover/openlogo-nd-50.png   /var/www/html/openlogo-nd-50.png

RUN chmod +x /usr/lib/cgi-bin/cdcover.pl /usr/lib/cgi-bin/cdlabelgen

RUN sed -i 's/Options Indexes FollowSymLinks/Options Indexes FollowSymLinks ExecCGI/g' /etc/apache2/sites-available/000-default.conf \
    && sed -i 's|DocumentRoot /var/www/html|DocumentRoot /var/www/html\nScriptAlias /cdcover.cgi /usr/lib/cgi-bin/cdcover.pl\n|g' /etc/apache2/sites-available/000-default.conf

EXPOSE 80

CMD ["apachectl", "-D", "FOREGROUND"]
