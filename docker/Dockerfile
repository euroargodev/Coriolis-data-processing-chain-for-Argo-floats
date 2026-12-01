FROM decargo-runtime:r2026a

LABEL org.opencontainers.image.source="https://github.com/euroargodev/Coriolis-data-processing-chain-for-Argo-floats"

ENV AGREE_TO_MATLAB_RUNTIME_LICENSE=yes
ENV MCR_CACHE_ROOT=/tmp/mcr_cache
ENV HOME=/tmp

# Le décodeur compilé par mcc
COPY build/decode_argo_2_nc_rt build/run_decode_argo_2_nc_rt.sh /opt/decArgo/
RUN chmod +x /opt/decArgo/decode_argo_2_nc_rt /opt/decArgo/run_decode_argo_2_nc_rt.sh

WORKDIR /work
ENTRYPOINT ["/opt/decArgo/run_decode_argo_2_nc_rt.sh", "/opt/matlabruntime/R2026a"]
