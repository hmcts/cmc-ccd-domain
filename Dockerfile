FROM hmctsprod.azurecr.io/base/node:26-alpine AS base
USER root
WORKDIR /opt/app
RUN mkdir -p /opt/app/.yarn && chown -R hmcts:hmcts /opt/app
USER hmcts
COPY --chown=hmcts:hmcts package.json yarn.lock .yarnrc.yml ./
COPY --chown=hmcts:hmcts .yarn/releases/ ./.yarn/releases/
COPY --chown=hmcts:hmcts .yarn/patches/ ./.yarn/patches/
RUN node .yarn/releases/yarn-3.8.7.cjs install --immutable --mode=skip-build && node .yarn/releases/yarn-3.8.7.cjs cache clean
COPY index.js ./
ENV NODE_CONFIG_DIR="/config"
CMD ["node", ".yarn/releases/yarn-3.8.7.cjs", "start"]
EXPOSE 3000
