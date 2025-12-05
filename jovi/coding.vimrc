""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"  Coding database and style configuration
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Prefer searching in tag file(s) first before cscope database(s)
autocmd BufEnter * set csto=1

" Using CTRL-/ to find functions calling this function
nmap <C-/> <C-\>s

" Git diff the currnet file
function GitDiff()
    :silent write
    :silent execute '!git diff --color=always -- ' . expand('%:p') . ' | less --RAW-CONTROL-CHARS'
    :redraw!
endfunction

" Git diff all
function GitDiffAll()
    :silent write
    :silent execute '!git diff --color=always -- | less --RAW-CONTROL-CHARS'
    :redraw!
endfunction

" Git diff the currnet file with branch
function GitDiffBranch()
    :silent write
    :silent execute '!git diff --color=always origin/$(git parent) -- ' . expand('%:p') . ' | less --RAW-CONTROL-CHARS'
    :redraw!
endfunction

" Git revert the currnet file
function GitRevert()
    let answer = confirm('Revert this file?', "&Yes\n&No", 1)
    if answer == 1
        :silent write
        :silent execute '!git checkout ' . expand('%:p')
        :redraw!
    endif
endfunction

function GitDiffEdit()
    :silent write
    :silent execute '!git difftool --tool=vimdiff --no-prompt ' . expand('%:p')
    :redraw!
endfunction

" Git blame the currnet file
function GitBlame()
    :silent write
    :silent execute '!git blame --color-lines --color-by-age -- ' . expand('%:p') . ' | less --RAW-CONTROL-CHARS'
    :redraw!
endfunction

" Git log the currnet file
function GitLog()
    :silent write
    :silent execute '!git log -- ' . expand('%:p') . ' | less --RAW-CONTROL-CHARS'
    :redraw!
endfunction

" Git branch
function! GitBranch()
    return system("git rev-parse --abbrev-ref HEAD 2>/dev/null | tr -d '\n'")
endfunction

function! StatuslineGit()
    let l:branchname = GitBranch()
    return strlen(l:branchname) > 0?'  '.l:branchname.' ':''
endfunction

" Default statusline:
"       :set statusline=%<%f\ %h%w%m%r%=%-14.(%l,%c%V%)\ %P
if strlen(StatuslineGit()) > 0
    hi GitBranchColor term=bold,reverse cterm=bold,reverse ctermfg=117 ctermbg=0 gui=bold,reverse
    "set statusline=%#GitBranchColor#
    "set statusline=%{StatuslineGit()}
    set statusline=%#StatusLine#
    set statusline+=%{expand('%:~:.')}
    "set statusline+=\ %f
    " Display the cursor position and line percentage in the right side.
    set statusline+=%=%-7.(%l,%c%V%)\ %P
endif

nnoremap <leader>gd :call GitDiff()<cr>
nnoremap <leader>gda :call GitDiffAll()<cr>
nnoremap <leader>gD :call GitDiffBranch()<cr>
nnoremap <leader>gr :call GitRevert()<cr>
nnoremap <leader>gb :call GitBlame()<cr>
nnoremap <leader>gl :call GitLog()<cr>

iabbrev jprintf printf ("%s:%d \| \n", __func__, __LINE__);<ESC>F\|l

" Make K open man pages from section 2 by default
autocmd FileType c setlocal keywordprg=man\ 3

" Support Stricdoc formatting
au BufRead,BufNewFile *.sdoc set filetype=sdoc
au BufRead,BufNewFile *.sgra set filetype=sdoc

" #ifdef wrapper
function! WrapWithIfdef()
    " Get the start and end of the visual selection
    let l:start_line = line("'<")
    let l:end_line   = line("'>")

    if l:start_line == 0 || l:end_line == 0
        echo "No visual selection"
        return
    endif

    " Ask for the feature name
    let l:feature = input("Enter feature name: ")
    if empty(l:feature)
        echo "Cancelled"
        return
    endif

    " Insert #endif after the selection
    call append(l:end_line, '#endif /* ' . l:feature . ' */')

    " Insert #ifdef before the selection
    call append(l:start_line - 1, '#ifdef ' . l:feature)
endfunction

" Visual mode mapping
xnoremap <leader>w :<C-u>call WrapWithIfdef()<CR>

function! WrapCurrentFunctionWithIfdef()
    " Ask for feature name
    let l:feature = input("Enter feature name: ")
    if empty(l:feature)
        echo "Cancelled"
        return
    endif

    " Save original cursor
    let l:pos = getpos('.')

    " Find the { that starts the function body
    let l:brace_line = search('{', 'bnW')
    if l:brace_line == 0
        echo "No function body found"
        return
    endif

    " Find the matching closing }
    call cursor(l:brace_line, 1)
    normal! %
    let l:end_line = line('.')

    " Find the function signature line (line before the brace)
    let l:start_line = l:brace_line - 1

    " Move up until we hit a non-empty, non-comment line
    while l:start_line > 0
        let l:text = getline(l:start_line)
        if l:text =~# '^\s*$' || l:text =~# '^\s*//'
            let l:start_line -= 1
        else
            break
        endif
    endwhile

    " Wrap
    call append(l:end_line, '#endif /* ' . l:feature . ' */')
    call append(l:start_line - 1, '#ifdef ' . l:feature)

    " Restore cursor
    call setpos('.', l:pos)

    echo "Wrapped function with #ifdef " . l:feature
endfunction

nnoremap <leader>f :call WrapCurrentFunctionWithIfdef()<CR>

