FROM docker.elastic.co/beats/filebeat:8.15.0

# Run as root during image build so we can set safe permissions on the config
USER root

# Copy the config into the image and lock permissions so Filebeat accepts it
COPY filebeat.yml /usr/share/filebeat/filebeat.yml
RUN chown root:root /usr/share/filebeat/filebeat.yml \
    && chmod 0644 /usr/share/filebeat/filebeat.yml

# Keep the default user
USER root
