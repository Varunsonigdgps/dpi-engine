# ---- Build stage ----
FROM gcc:13 AS build
WORKDIR /src
COPY include/ include/
COPY src/ src/
RUN g++ -std=c++17 -pthread -O2 -I include -o dpi_engine \
        src/dpi_mt.cpp src/pcap_reader.cpp src/packet_parser.cpp \
        src/sni_extractor.cpp src/types.cpp \
 && g++ -std=c++17 -O2 -I include -o dpi_simple \
        src/main_working.cpp src/pcap_reader.cpp src/packet_parser.cpp \
        src/sni_extractor.cpp src/types.cpp

# ---- Runtime stage ----
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libstdc++6 \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /usr/local/lib64/libstdc++.so.6* /usr/local/lib64/
ENV LD_LIBRARY_PATH=/usr/local/lib64
COPY --from=build /src/dpi_engine /src/dpi_simple /usr/local/bin/
COPY test_dpi.pcap /app/samples/test_dpi.pcap
VOLUME ["/data"]
ENTRYPOINT ["dpi_engine"]
CMD ["/app/samples/test_dpi.pcap", "/tmp/output.pcap"]
