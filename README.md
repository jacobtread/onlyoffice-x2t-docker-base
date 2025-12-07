# OnlyOffice X2T Docker Base

This is a base docker image layer for creating converter servers based on a light weight version
of [onlyoffice/documentserver](https://hub.docker.com/r/onlyoffice/documentserver) based on the x2t utility.

The onlyoffice/documentserver image is very large and uses around 1GB of memory at idle due to it also
running postgres, rabbitmq, reddis, nginx, and various other services which is way overkill for just using the x2t utility.
