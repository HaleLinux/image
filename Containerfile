# The same steps as tooling/colab/build-image.sh, for any machine with podman.
# Put the finished "make install" trees of the other repositories into parts/ first, and the repository desktop into sources/desktop.
FROM quay.io/fedora/fedora-bootc:45 AS packages
COPY packages /ctx/packages
COPY build /ctx/build
RUN /ctx/build/10-packages.sh

# Compilers and headers stay in here.
FROM packages AS native
RUN /ctx/build/15-native.sh prepare
COPY sources/desktop /src
RUN mkdir /result && /ctx/build/15-native.sh make /src /result

FROM packages
COPY . /ctx
COPY --from=native /result/ /
RUN rm -rf /ctx/sources; if [ -d /ctx/parts ]; then cp -a /ctx/parts/. /; fi \
 && /ctx/build/20-system.sh && /ctx/build/30-initramfs.sh && /ctx/build/40-finish.sh && rm -rf /ctx
LABEL containers.bootc=1 org.opencontainers.image.title=Hale
