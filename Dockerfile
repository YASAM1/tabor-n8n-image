# Charles's n8n on Render + pdf-lib for the Code node (Bates stamping, PDF splitting). PREPARED, NOT APPLIED: needs Masai's approval.
# Same n8n version and image digest the service runs today (Render deploy dep-dc9jmmm8bjmc73bn8q8g, Dec 4, 2026), so no DB migration happens.
# Multi-stage: pdf-lib is installed with npm in a plain Node image and only the finished node_modules folders are copied,
# so n8n's own dependency tree is never re-resolved by npm.
FROM node:22-alpine AS deps
WORKDIR /deps
RUN npm init -y >/dev/null && npm install --omit=dev --no-audit --no-fund pdf-lib@1.17.1

FROM docker.io/n8nio/n8n:3.4.4@sha256:7281f487a2a31e0ecc9cb475f99893da3ec02340901d10bc2479b03ee0a4bf29
USER root
# n8n's internal task runner resolves Code-node modules from n8n's own node_modules.
COPY --from=deps /deps/node_modules/ /usr/local/lib/node_modules/n8n/node_modules/
# Build-time check: fails the build if the runner could not resolve pdf-lib.
RUN node -e "const p=require.resolve('pdf-lib',{paths:['/usr/local/lib/node_modules/n8n/node_modules/@n8n/task-runner']});console.log('pdf-lib at',p)"
USER node
# Allowlist ONLY pdf-lib (set here and as a Render env var; either is enough).
ENV NODE_FUNCTION_ALLOW_EXTERNAL=pdf-lib
