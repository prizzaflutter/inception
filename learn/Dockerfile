FROM node:14
  
WORKDIR /app

COPY package.json .

ARG NODE_MODE

RUN if [ "$NODE_MODE" = "production" ]; \
    then npm install --only=production; \
    else npm install; \
    fi

ENV PORT=4000

COPY . .

EXPOSE ${PORT}

CMD [ "npm", "start" ]