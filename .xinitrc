setxkbmap -option caps:escape pl
xrdb -merge ~/.Xresources
xsettingsd &
exec awesome
