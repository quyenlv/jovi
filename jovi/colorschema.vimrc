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
" send OSC 12 to set it on start and OSC 112 to reset it on exit.
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
hi Cursor           guifg=white guibg=grey
hi lCursor          guifg=white guibg=grey

" Sent from autocmds rather than appended to t_ti/t_te: inside tmux,
" Vim 9.x rewrites t_ti after the vimrc (focus events), dropping it.
function! s:SendCursorColor(seq)
    if exists('*echoraw')
        call echoraw(a:seq)
    elseif filewritable('/dev/tty')
        " Write straight to the terminal: no shell, no redraw, and safe
        " to run while a :terminal job (fzf) owns the screen.
        call writefile([a:seq], '/dev/tty', 'b')
    else
        silent execute "!printf '" . a:seq . "'"
        redraw!
    endif
endfunction

if !has("gui_running") && &term =~ 'xterm\|rxvt\|screen\|tmux\|alacritty\|kitty'
    augroup JoviCursorColor
        autocmd!
        autocmd VimEnter * call s:SendCursorColor("\<Esc>]12;grey\x7")
        autocmd VimLeave * call s:SendCursorColor("\<Esc>]112\x7")
        if exists('##VimResume')
            autocmd VimResume  * call s:SendCursorColor("\<Esc>]12;grey\x7")
            autocmd VimSuspend * call s:SendCursorColor("\<Esc>]112\x7")
        endif
        " Entering and leaving a :terminal window (e.g. the fzf split of
        " :Fc) makes Vim reset the cursor colour to the terminal default
        " (white); the timer runs after that reset and sets grey again.
        if exists('##TerminalOpen') && has('timers')
            autocmd TerminalOpen * call s:WatchTerminalCursor()
        endif
    augroup END

    function! s:RestoreCursorColor(...)
        call s:SendCursorColor("\<Esc>]12;grey\x7")
    endfunction

    function! s:WatchTerminalCursor()
        call timer_start(10, function('s:RestoreCursorColor'))
        autocmd JoviCursorColor BufEnter,BufLeave <buffer>
            \ call timer_start(10, function('s:RestoreCursorColor'))
    endfunction
endif
