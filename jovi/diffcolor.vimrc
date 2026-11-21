"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => Colors and Fonts
" https://michurin.github.io/xterm256-color-picker/
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Restore default colors
hi clear
set background=light 

if exists("syntax_on")
    syntax reset
endif
let g:colors_name="jdiff"

hi DiffAdd ctermbg=darkgreen ctermfg=white
hi DiffDelete ctermbg=darkred ctermfg=white
hi DiffChange ctermbg=darkblue ctermfg=white
hi DiffText ctermbg=blue ctermfg=white

" Custom colors for diff mode in GUI
hi DiffAdd guibg=#005f00 guifg=#ffffff
hi DiffDelete guibg=#5f0000 guifg=#ffffff
hi DiffChange guibg=#00005f guifg=#ffffff
hi DiffText guibg=#0000af guifg=#ffffff
