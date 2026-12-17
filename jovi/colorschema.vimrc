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
let g:colors_name="jovi"

hi Normal           ctermfg=16  ctermbg=230

hi Comment          ctermfg=20

hi Constant         ctermfg=196
hi Number           ctermfg=196
hi String           ctermfg=18
hi Character        ctermfg=18

hi Identifier       ctermfg=18
hi Function         ctermfg=18
hi cFunction        ctermfg=18
hi cUserFunction    ctermfg=28

hi Statement        ctermfg=196
hi Conditional      ctermfg=196  
hi Operator         ctermfg=28

hi PreProc          ctermfg=28

hi Type             ctermfg=28
hi Structure        ctermfg=196

hi Special          ctermfg=28
hi cBraces          ctermfg=90
hi Delimiter        ctermfg=90

hi VertSplit        ctermfg=7   ctermbg=0
hi StatusLineNC     ctermfg=7   ctermbg=0
hi StatusLine       ctermfg=11  ctermbg=0
hi FoldColumn       ctermfg=0   ctermbg=7
hi LineNr           ctermfg=8

hi Search           ctermfg=15  ctermbg=18
hi Visual           ctermfg=15  ctermbg=18
hi CursorLine       ctermfg=15  ctermbg=18
hi Directory        ctermfg=20
hi NonText          ctermfg=18

hi SrcExpl_HighLight ctermfg=15 ctermbg=18

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Vim tab color
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
hi TabLineFill ctermfg=DarkGray ctermbg=DarkGreen

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" sh - This covers the "normal" Unix (Bourne) sh, bash and the Korn shell
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
hi shSetList        ctermfg=16

" define line highlight color
hi LineHighlight ctermfg=15  ctermbg=126

hi DiffAdd term=bold ctermbg=195 guibg=#ABF5D1

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Cursor color: grey
" Terminal Vim cannot color the cursor via highlight groups, so
" send OSC 12 to set it. Never send OSC 112 (reset): the terminal
" default is white, and the cursor must stay grey after Vim too.
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
hi Cursor           guifg=white guibg=grey
hi lCursor          guifg=white guibg=grey

" Sent from autocmds rather than appended to t_ti/t_te: inside tmux,
" Vim 9.x rewrites t_ti after the vimrc (focus events), dropping it.
function! s:SetGreyCursor()
    let l:seq = "\<Esc>]12;grey\x7"
    if exists('*echoraw')
        call echoraw(l:seq)
    elseif filewritable('/dev/tty')
        " Write straight to the terminal: no shell, no redraw, and safe
        " to run while a :terminal job (fzf) owns the screen.
        call writefile([l:seq], '/dev/tty', 'b')
    else
        silent execute "!printf '" . l:seq . "'"
        redraw!
    endif
endfunction

if !has("gui_running") && &term =~ 'xterm\|rxvt\|screen\|tmux\|alacritty\|kitty'
    " Vim sets the cursor colour of a :terminal window (e.g. the fzf
    " split of :Fc) through t_SC/t_EC, and on leaving it sends an empty
    " colour, which resets the cursor to white. Clearing them stops Vim
    " from touching the cursor colour at all.
    set t_SC= t_EC=

    augroup JoviCursorColor
        autocmd!
        autocmd VimEnter,VimLeave * call s:SetGreyCursor()
        if exists('##VimResume')
            autocmd VimResume,VimSuspend * call s:SetGreyCursor()
        endif
    augroup END
endif
