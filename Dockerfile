FROM caddy:alpine

# Install htpasswd for password hashing (apache2-utils package)
RUN apk add --no-cache apache2-utils gettext

# Copy template and entrypoint scriptok 
COPY ./Caddyfile.template /etc/caddy/Caddyfile.template
COPY ./docker-entrypoint.sh /docker-entrypoint.sh

# Make entrypoint executable
RUN chmod +x /docker-entrypoint.sh

# Set entrypoint
ENTRYPOINT ["/docker-entrypoint.sh"]