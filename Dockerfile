# Stage 0: build the gem
FROM jruby:9.4 AS build-gem

WORKDIR /build

COPY Gemfile ./
COPY logstash-service-ip-map-plugin.gemspec ./

RUN bundle install

COPY lib /build/lib

RUN gem build logstash-service-ip-map-plugin.gemspec -o ipmap.gem

# Stage 1: build logstash
FROM docker.elastic.co/logstash/logstash-oss:9.4.3

COPY --from=build-gem /build/ipmap.gem /ipmap.gem
COPY logstash.yml /usr/share/logstash/config/logstash.yml

USER root
RUN printf '\nlogger.jsonlines.name = logstash.codecs.jsonlines\nlogger.jsonlines.level = warn\n' >> /usr/share/logstash/config/log4j2.properties
RUN /usr/share/logstash/bin/logstash-plugin install /ipmap.gem
