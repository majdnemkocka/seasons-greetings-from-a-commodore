#!/bin/sh
# telefon.sh be.mp4 ki.mp4 : telefonon megnyithato valtozat. Ket kockat atlagol (a szinvaltogatas igy nem villog), 25 kep/mp, 576 keppont szeles.
ffmpeg -v error -y -i "$1" -vf "tmix=frames=2,framestep=2,scale=576:-2:flags=area" -c:v libx264 -preset medium -crf ${CRF:-28} -pix_fmt yuv420p -c:a aac -b:a 64k -movflags +faststart "$2"; ls -l "$2"
