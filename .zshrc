print -P "👋  %F{green}مرحباً، %F{red}حـسنو ف %F{yellow}مـصـطفى %f 😊 "
print -l " "  " "
fastfetch|lolcat
print -l " "
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
#ZSH_THEME="robbyrussell"
ZSH_THEME="powerlevel10k/powerlevel10k"


# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change the frequency the auto-updater is run (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line to set how old an update must be before it's applied, manually or via the auto-updater (in days).
# zstyle ':omz:update' cooldown 10

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=( 
    # other plugins...
    zsh-autosuggestions
    git
    python
    pip
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
alias teams='/usr/bin/firefoxpwa site launch 01M6W2F84MPJNRSMPKY4QA6EEK --protocol'
alias contact='busctl --user call org.pipewire.Telephony /org/pipewire/Telephony/ag1 org.pipewire.Telephony.AudioGateway1 Dial s'
alias whatsapp='/usr/bin/firefoxpwa site launch 01M6G6JR4JKD02N5GZSDFKTK82 --protocol'
alias mtk='./mtk_gui.py'
alias c='clear'
alias cff='clear&&fastfetch|lolcat'
alias shot='flameshot gui'
alias txt='frog'
alias r='reboot'
alias rt='shutdown -r'
alias s='shutdown'
alias اقفل='shutdown now'
alias رستر='reboot'
alias sn='shutdown now' 
alias duck='~/Downloads/DuckStation/DuckStation-x64.AppImage'
alias mobile='scrcpy'
alias retro='~/Downloads/RetroArch/RetroArch-Linux-x86_64.AppImage'
alias py='python3'
alias python='python3'
alias update-all='sudo apt update  && sudo snap refresh && flatpak update -y'
alias upgrade='sudo apt upgrade -y'
alias chrome='google-chrome-stable'
alias brave='brave-browser'
alias ps2='~/Downloads/PCSX2/pcsx2-v2.8.2-linux-appimage-x64-Qt.AppImage'
alias nf='neofetch'
alias ff='fastfetch'
alias hassanoof='figlet -f slant "hello hassanoof" | lolcat'
alias khadija='figlet -f slant "hello khadija" | lolcat'
alias rooza='figlet -f slant "hello rooza" | lolcat'
alias fayrooza='figlet -f slant "hello fayrooza" | lolcat'
alias فيروز='figlet -f slant "hello فيروز" | lolcat'
alias adooma='figlet -f slant "hello adooma" | lolcat'
alias khokha='figlet -f slant "hello khokha" | lolcat'
alias baba='figlet -f slant "hello Mostafa" | lolcat'
alias mama='figlet -f slant "hello Laila" | lolcat'
alias omzl='figlet -f slant "oh my zsh" | lolcat'
alias العام='mpv  https://live.eu-north-1a.cf.dmcdn.net/sec2\(_bFma5lgrSh5xuaSROc67RWMVsxvgGMKHM9Ncp_3BVxYXk3y4GPEtcEXTjSF_Nkv8ovYaLfKfsikZWKAe3grlR_Hq-ej7U4prYjryknA_aZ-XoxHt7W6k9H-_WZFeUL-\)/dm/3/x8n6dt3/s/live-480.m3u8 --no-video'
alias الشباب='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(3h-rZA5tIajJ_-JWZAf_EqFLXhhA7cdew2843D48gxAAuHgBN5NySpBp7gwObIWkvilboZhwt94jd74-8Pm2N_0o2q9PRXXRwvcHiHDMwbyTaXVVjG7AyzZxw375kl8W\)/dm/3/x8n6dzo/s/live-480.m3u8 --no-video'
alias 108.0='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(3h-rZA5tIajJ_-JWZAf_EqFLXhhA7cdew2843D48gxAAuHgBN5NySpBp7gwObIWkvilboZhwt94jd74-8Pm2N_0o2q9PRXXRwvcHiHDMwbyTaXVVjG7AyzZxw375kl8W\)/dm/3/x8n6dzo/s/live-480.m3u8 --no-video'
alias ffl='fastfetch | lolcat'
alias  91.5='mpv https://live.eu-north-1b.cf.dmcdn.net/sec2\(x8vVCPeRgQ8pZILrU5A9rmu9aTN9BkFoqAd4n_FbsdErvEmvt1bFx2L8X7-vRj0FGNuXmPDv5LJioyAberdQOLu97xB-fN7us5p7du_K8-VngyttRZOUpCFE06ABg_lg\)/dm/3/x8n6eci/s/live-480.m3u8 --no-video'
alias الثقافي='mpv https://live.eu-north-1b.cf.dmcdn.net/sec2\(x8vVCPeRgQ8pZILrU5A9rmu9aTN9BkFoqAd4n_FbsdErvEmvt1bFx2L8X7-vRj0FGNuXmPDv5LJioyAberdQOLu97xB-fN7us5p7du_K8-VngyttRZOUpCFE06ABg_lg\)/dm/3/x8n6eci/s/live-480.m3u8 --no-video'
alias اغاني='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(y6JA21VIN5S1kg29rsbyMbhLlW6ZnRcS4zWqWAMgc_0DcT2T1vQz0MvD6TRdrbyJfk66wlrupyNmfKfkiVRLsS5jeRs0QJoiX5b8-yz9sNAKEAMB6qaiCir9PHib4VIL\)/dm/3/x8n6dyz/s/live-480.m3u8 --no-video'
alias القاهرة='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(4PyFYoJO7gr6ZsEsqhd7DVEzsRDLhUoWks_xMPc46SERUcouBwlOiSrLk8SGqYx3japbev3TQHlvsqElW4cVUCELZ2LwvEcaLrjFK5-tq1KvnLA2eFk3dVMnd1f8Ep1c\)/dm/3/x8n6ebs/s/live-480.m3u8 --no-video'
alias 95.4='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(4PyFYoJO7gr6ZsEsqhd7DVEzsRDLhUoWks_xMPc46SERUcouBwlOiSrLk8SGqYx3japbev3TQHlvsqElW4cVUCELZ2LwvEcaLrjFK5-tq1KvnLA2eFk3dVMnd1f8Ep1c\)/dm/3/x8n6ebs/s/live-480.m3u8 --no-video'
alias الأوروبي='mpv https://live.eu-north-1b.cf.dmcdn.net/sec2\(9zM60GYMGyxwJLZl0OnncfT6hbWtrI0Lihtn0znLXPMZeKX5dK7RzMhbPAyK2jCJrIpObMb8xZSjdpdor1wqGdwFjwZHzmjbMHV3twORvtlQFy3ViCwaIuqz_iJX4izO\)/dm/3/x8n6e6w/s/live-480.m3u8 --no-video'
alias الشرق='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(VmsflDmKNuU7BSXDR_O8bwV5g7mUJ_6WoGWGKr3FEfUoZ_xc4EIDszZRI0oYhOX62BRWR6M45zQ-W0Wa-zw0JyElqckJkZccJvqbIMmCHbyBxZJbD8tpMa8nLAr3LovP\)/dm/3/x8n6drt/s/live-480.m3u8 --no-video'
alias 89.5='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(VmsflDmKNuU7BSXDR_O8bwV5g7mUJ_6WoGWGKr3FEfUoZ_xc4EIDszZRI0oYhOX62BRWR6M45zQ-W0Wa-zw0JyElqckJkZccJvqbIMmCHbyBxZJbD8tpMa8nLAr3LovP\)/dm/3/x8n6drt/s/live-480.m3u8 --no-video'
alias 88.7='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(NDh5QX83sAAkMdTiyVI0aBSpD7stkxcB__t0_iFH-Bbf1mXzKmfVIRna8r7a5w7zpcSZNXBN-NTPkNY22GHyU1DKyD8yW_yPn76s1PuNrMA2IMC0lWheMDgrm94fRKWc\)/dm/3/x8n6dpk/s/live-480.m3u8 --no-video'
alias مصر='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(NDh5QX83sAAkMdTiyVI0aBSpD7stkxcB__t0_iFH-Bbf1mXzKmfVIRna8r7a5w7zpcSZNXBN-NTPkNY22GHyU1DKyD8yW_yPn76s1PuNrMA2IMC0lWheMDgrm94fRKWc\)/dm/3/x8n6dpk/s/live-480.m3u8 --no-video'
alias القدس='mpv https://quran-radio.org:8440/\;\?type\=http\&nocache\=29'
alias العرب='mpv https://live.eu-north-1a.cf.dmcdn.net/sec2\(0zyHubfsxK9-sRW4pYn-ECSz4Hu8Qsv2UX64LMOkykdN6N0qecBLDQwiyV5-p1XVNEsqkzKEqgpPVeyEQmo4nZDGbi360RLpgeVBZkNmKPEBiGY31XFS9Ehr22cowIqE\)/dm/3/x8n6dqq/s/live-480.m3u8 --no-video' 
alias تفسير='mpv https://qurango.net/radio/tafseer'
alias قرآن='mpv https://n07.radiojar.com/8s5u5tpdtwzuv\?rj-ttl\=5\&rj-tok\=AAABoMG-cBMAgH4iTwZ7OMzFuw --no-video'
alias قران='mpv https://n07.radiojar.com/8s5u5tpdtwzuv\?rj-ttl\=5\&rj-tok\=AAABoMG-cBMAgH4iTwZ7OMzFuw --no-video'
alias القرآن_الكريم='mpv https://n07.radiojar.com/8s5u5tpdtwzuv\?rj-ttl\=5\&rj-tok\=AAABoMG-cBMAgH4iTwZ7OMzFuw --no-video'
alias quran='mpv https://n07.radiojar.com/8s5u5tpdtwzuv\?rj-ttl\=5\&rj-tok\=AAABoMG-cBMAgH4iTwZ7OMzFuw --no-video'
alias 98.2='mpv https://n07.radiojar.com/8s5u5tpdtwzuv\?rj-ttl\=5\&rj-tok\=AAABoMG-cBMAgH4iTwZ7OMzFuw --no-video'
alias الجزيرة='mpv https://live-hls-web-aja-gcp.thehlive.com/VOICE-AJA/01.m3u8'
alias jazeera='mpv https://live-hls-web-aje-gcp.thehlive.com/VOICE-AJE/01.m3u8'
alias 100.6='mpv https://audio.nrpstream.com/listen/nogoumfm/radio.mp3'
alias نجوم='mpv https://audio.nrpstream.com/listen/nogoumfm/radio.mp3'
alias 92.7='mpv https://megafm927.radioca.st/stream\?type\=http\&nocache\=76'
alias ميجا='mpv https://megafm927.radioca.st/stream\?type\=http\&nocache\=76'
alias 90.90='mpv https://9090video.mobtada.com/hls/0/stream.m3u8 --no-video'
alias 9090='mpv https://9090video.mobtada.com/hls/0/stream.m3u8 --no-video'
alias هيتس='mpv https://radiohits882.radioca.st/;'
alias 88.2='mpv https://radiohits882.radioca.st/;'
alias نغم='mpv https://ahmsamir.radioca.st/stream'
alias 105.3='mpv https://ahmsamir.radioca.st/stream'
alias نايل='mpv https://audio.nrpstream.com/listen/nile_fm/radio.mp3'
alias  104.2='mpv https://audio.nrpstream.com/listen/nile_fm/radio.mp3'
alias المحطة='mpv https://mahatetmasr.com/wp-content/uploads/2026/01/%D8%A7%D9%84%D9%85%D8%A7%D8%B6%D9%8A-%D8%B9%D9%85%D8%B1%D9%88-%D8%AF%D9%8A%D8%A7%D8%A8-1992.mp3 --no-video'
alias شعبي='mpv https://radio95.radioca.st/;'
alias 95.0='mpv https://radio95.radioca.st/;'
alias 92.1='mpv https://nrjstreaming.ahmed-melege.com/nrjegypt'
alias nrj='mpv https://nrjstreaming.ahmed-melege.com/nrjegypt'
alias اون='mpv https://carina.streamerr.co:2020/stream/OnSportFM'
alias onsportfm='mpv https://carina.streamerr.co:2020/stream/OnSportFM'
alias 93.7='mpv https://carina.streamerr.co:2020/stream/OnSportFM'
alias 90s='mpv https://eu1.fastcast4u.com/proxy/prontofm?mp=/1'
alias ميكس='mpv https://stream-159.zeno.fm/na3vpvn10qruv\?zt\=eyJhbGciOiJIUzI1NiJ9.eyJzdHJlYW0iOiJuYTN2cHZuMTBxcnV2IiwiaG9zdCI6InN0cmVhbS0xNTkuemVuby5mbSIsInRtIjpmYWxzZSwicnR0bCI6NSwianRpIjoiV1RpYlBCUnZTOUdnSmctQXhWX3pRZyIsImlhdCI6MTc2NzM5MzE0NCwiZXhwIjoxNzY3MzkzMjA0fQ.oXb3_SluF6KWuk3Fr334no2BNDqwp2Z1nlFb4GA35BQ --no-video'
alias 87.8='mpv https://stream-159.zeno.fm/na3vpvn10qruv\?zt\=eyJhbGciOiJIUzI1NiJ9.eyJzdHJlYW0iOiJuYTN2cHZuMTBxcnV2IiwiaG9zdCI6InN0cmVhbS0xNTkuemVuby --no-video'
#alias 87.8='mpv https://stream-159.zeno.fm/na3vpvn10qruv\?zt\=eyJhbGciOiJIUzI1NiJ9.eyJzdHJlYW0iOiJuYTN2cHZuMTBxcnV2IiwiaG9zdCI6InN0cmVhbS0xNTkuemVuby5mbSIsInRtIjpmYWxzZSwicnR0bCI6NSwianRpIjoiV1RpYlBCUnZTOUdnSmctQXhWX3pRZyIsImlhdCI6MTc2NzM5MzE0NCwiZXhwIjoxNzY3MzkzMjA0fQ.oXb3_SluF6KWuk3Fr334no2BNDqwp2Z1nlFb4GA35BQ'
#alias 87.8='https://stream-159.zeno.fm/na3vpvn10qruv\?zt\=eyJhbGciOiJIUzI1NiJ9.eyJzdHJlYW0iOiJuYTN2cHZuMTBxcnV2IiwiaG9zdCI6InN0cmVhbS0xNTkuemVuby'
alias الجونة='mpv http://82.201.132.237:8000/;'
alias روتانا='mpv https://rotanafm128.radioca.st/\;:80/\;stream.mp3'
alias العربية='https://fm.alarabiya.net/fm/myStream/chunklist_w357278610.m3u8 --no-video'
alias bbc='mpv http://stream.live.vc.bbcmedia.co.uk/bbc_world_service'
alias sky='mpv https://radio.skynewsarabia.com/stream/radio/skynewsarabia'
alias سكاي='mpv https://radio.skynewsarabia.com/stream/radio/skynewsarabia'
alias العربي='mpv https://l3.itworkscdn.net/alarabyradiolive/alarabyradio_audio/icecast.audio'
alias img='eog'
alias record='ffmpeg -f x11grab -r 60 -s 1920x1080 -i :0.0 -f pulse -ac 2 -i default ~/Videos/rec.mp4'
alias logout='loginctl terminate-user hassanoof'
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Created by `pipx` on 2026-11-22 16:18:33
export PATH="$PATH:/home/hassanoof/.local/bin"
alias vid="yt-dlp --js-runtimes node --cookies-from-browser firefox -P \"$HOME/Videos/my_videos\" --no-playlist"
alias aud="yt-dlp --js-runtimes node --cookies-from-browser firefox -x --audio-format mp3 --audio-quality 0 -P \"$HOME/Music/my_music\" --no-playlist"
alias vidpl="yt-dlp --js-runtimes node --cookies-from-browser firefox -o \"$HOME/Videos/my_videos/%(playlist_title)s/%(playlist_index)s - %(title)s.%(ext)s\" --yes-playlist"
alias audpl="yt-dlp --js-runtimes node --cookies-from-browser firefox -x --audio-format mp3 --audio-quality 0 -o \"$HOME/Music/my_music/%(playlist_title)s/%(playlist_index)s - %(title)s.%(ext)s\" --yes-playlist"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh


# \D9\84\D9\88\D9\86 \D8\A7\D9\84\D9\85\D8\B3\D8\A7\D8\B1 \D9\85\D8\B9 \D9\83\D9\84 cd: \D8\B3\D9\85\D8\A7\D9\88\D9\8A\D8\8C \D9\88\D8\B1\D8\AF\D9\8A\D8\8C \D9\81\D9\8A\D8\B1\D9\88\D8\B2\D9\8A\D8\8C \D8\A8\D8\B1\D8\AA\D9\82\D8\A7\D9\84\D9\8A\D8\8C \D9\84\D8\A7\D9\81\D9\86\D8\AF\D8\B1
typeset -ga _dir_colors=(87 204 79 215 183)
typeset -gi _dir_color_idx=0
_cycle_dir_color() {
  _dir_color_idx=$(( (_dir_color_idx % ${#_dir_colors}) + 1 ))
  typeset -g POWERLEVEL9K_DIR_BACKGROUND=${_dir_colors[_dir_color_idx]}
  (( $+functions[p10k] )) && p10k reload
}
autoload -Uz add-zsh-hook
# add-zsh-hook chpwd _cycle_dir_color
# _cycle_dir_color

# \D9\84\D9\88\D9\86 \D8\A7\D9\84\D9\85\D8\B3\D8\A7\D8\B1 \D9\85\D8\B9 \D9\83\D9\84 cd: \D8\B3\D9\85\D8\A7\D9\88\D9\8A\D8\8C \D9\88\D8\B1\D8\AF\D9\8A\D8\8C \D9\81\D9\8A\D8\B1\D9\88\D8\B2\D9\8A\D8\8C \D8\A8\D8\B1\D8\AA\D9\82\D8\A7\D9\84\D9\8A\D8\8C \D9\84\D8\A7\D9\81\D9\86\D8\AF\D8\B1
typeset -ga _dir_colors=(87 204 79 215 183)
typeset -gi _dir_color_idx=0
_cycle_dir_color() {
  _dir_color_idx=$(( (_dir_color_idx % ${#_dir_colors}) + 1 ))
  typeset -g POWERLEVEL9K_DIR_BACKGROUND=${_dir_colors[_dir_color_idx]}
  (( $+functions[p10k] )) && p10k reload
}
autoload -Uz add-zsh-hook
# add-zsh-hook chpwd _cycle_dir_color
# _cycle_dir_color

# \D9\84\D9\88\D9\86 \D8\A7\D9\84\D9\85\D8\B3\D8\A7\D8\B1 \D9\85\D8\B9 \D9\83\D9\84 cd: \D8\B3\D9\85\D8\A7\D9\88\D9\8A\D8\8C \D9\88\D8\B1\D8\AF\D9\8A\D8\8C \D9\81\D9\8A\D8\B1\D9\88\D8\B2\D9\8A\D8\8C \D8\A8\D8\B1\D8\AA\D9\82\D8\A7\D9\84\D9\8A\D8\8C \D9\84\D8\A7\D9\81\D9\86\D8\AF\D8\B1
typeset -ga _dir_colors=(87 204 79 215 183)
typeset -gi _dir_color_idx=0
_cycle_dir_color() {
  _dir_color_idx=$(( (_dir_color_idx % ${#_dir_colors}) + 1 ))
  typeset -g POWERLEVEL9K_DIR_BACKGROUND=${_dir_colors[_dir_color_idx]}
  (( $+functions[p10k] )) && p10k reload
}
autoload -Uz add-zsh-hook
# add-zsh-hook chpwd _cycle_dir_color
# _cycle_dir_color
TRAPWINCH() {
  zle && zle clear-screen
}
