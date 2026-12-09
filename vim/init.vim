" Neovim usa a mesma config e os mesmos plugins do Vim (~/.vimrc e ~/.vim)
set runtimepath^=~/.vim runtimepath+=~/.vim/after
let &packpath = &runtimepath
source ~/.vimrc
