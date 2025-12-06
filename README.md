```
     _      _     _                          _                         
    | |    | |   (_)                        | |                        
  __| | ___| |__  _  __ _ _ __ ______ ___ __| | ___ _____   _____ _ __ 
 / _` |/ _ \ '_ \| |/ _` | '_ \______/ __/ _` |/ __/ _ \ \ / / _ \ '__|
| (_| |  __/ |_) | | (_| | | | |    | (_| (_| | (_| (_) \ V /  __/ |   
 \__,_|\___|_.__/|_|\__,_|_| |_|     \___\__,_|\___\___/ \_/ \___|_|   
                                                                       
                            D 0 c k 3 r 1 z 3 d
```
# debian-cdcover
This project is a Dockerized version of the classic Debian CD/DVD cover and label generator.

It is a CGI Perl script (originally inspired by `cdlabelgen`) that produces PostScript or PDF artwork for:
- Normal and slim CD covers
- CD envelopes
- DVD inlays and DVD covers (including slim)
- CD/DVD disc labels

The output uses the Debian Open Use Logo artwork and lets you customize:
- Debian release (`stable`, `testing`, `unstable`, etc.)
- Architecture (`amd64`, `i386`, ...)
- Set type (Official / Unofficial)
- Disc number / description
- Date and various layout options

This repository packages the original script, templates and helper binary into a Docker image with Apache + CGI, so you can run the generator locally with a single command.

## How to run
From the project root:
```sh
docker compose up --build
```
Then open the generator in your browser:
http://localhost:8080/cdcover.cgi
