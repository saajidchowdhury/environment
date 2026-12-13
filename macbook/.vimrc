filetype plugin indent on
set tabstop=4
set shiftwidth=4
set expandtab
set number
set hlsearch
syntax enable
inoremap <Esc> <Esc>:w<CR>
au BufNewFile *.cpp 0r ~/.vim/temp.cpp
au BufNewFile *.py 0r ~/.vim/temp.py
au BufNewFile *.tex 0r ~/.vim/temp.tex
command G w | !g++ -std=c++23 %
command J %y+
"set clipboard=unnamedplus
