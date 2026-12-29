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
    :silent execute '!git diff --color=always origin/$(git parent)... -- ' . expand('%:p') . ' | less --RAW-CONTROL-CHARS'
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
function GitBlameFile()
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
nnoremap <leader>gB :call GitBlameFile()<cr>
nnoremap <leader>gl :call GitLog()<cr>
nmap <silent><leader>gb :GitBlame<CR>

iabbrev jprintf printf ("%s:%d \| \n", __func__, __LINE__);<ESC>F\|l

" Make K open man pages from section 2 by default
autocmd FileType c setlocal keywordprg=man\ 3

" Make the section motions find a function's braces even when '{' is on the same
" line as the function name (see :help section). These must stay recursive: ]]
" and [] use [[ and ][. Headers are included since Vim detects *.h as cpp.
augroup jovi_c_sections
    autocmd!
    autocmd FileType c,cpp nmap <buffer> <silent> [[ ?{<CR>w99[{
    autocmd FileType c,cpp nmap <buffer> <silent> ][ /}<CR>b99]}
    autocmd FileType c,cpp nmap <buffer> <silent> ]] j0[[%/{<CR>
    autocmd FileType c,cpp nmap <buffer> <silent> [] k$][%?}<CR>
augroup END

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


" Sphinx code-block: add the visually selected lines to :emphasize-lines:
function! s:ParseLineSpec(spec)
    let l:nums = {}
    for l:item in split(substitute(a:spec, '\s', '', 'g'), ',')
        if l:item =~# '^\d\+-\d\+$'
            let [l:a, l:b] = map(split(l:item, '-'), 'str2nr(v:val)')
            for l:n in range(l:a, l:b)
                let l:nums[l:n] = 1
            endfor
        elseif l:item =~# '^\d\+$'
            let l:nums[str2nr(l:item)] = 1
        endif
    endfor
    return sort(map(keys(l:nums), 'str2nr(v:val)'), 'n')
endfunction

function! s:FormatLineSpec(nums)
    let l:parts = []
    let l:i = 0
    while l:i < len(a:nums)
        let l:j = l:i
        while l:j + 1 < len(a:nums) && a:nums[l:j + 1] == a:nums[l:j] + 1
            let l:j += 1
        endwhile
        call add(l:parts, l:i == l:j ? a:nums[l:i] : a:nums[l:i] . '-' . a:nums[l:j])
        let l:i = l:j + 1
    endwhile
    return join(l:parts, ',')
endfunction

function! SphinxEmphasizeLines() range
    let l:start_line = a:firstline
    let l:end_line   = a:lastline

    " Find the enclosing code-block directive
    let l:directive = 0
    for l:lnum in range(l:start_line, 1, -1)
        if getline(l:lnum) =~# '^\s*\.\.\s\+\(code-block\|code\|sourcecode\)::'
            let l:directive = l:lnum
            break
        endif
    endfor
    if l:directive == 0
        echo "No code-block directive found above the selection"
        return
    endif

    " Walk the option lines (:name: value) that follow the directive
    let l:emph_line = 0
    let l:opt_indent = ''
    let l:lnum = l:directive + 1
    while l:lnum <= line('$') && getline(l:lnum) =~# '^\s\+:[^:]\+:'
        if empty(l:opt_indent)
            let l:opt_indent = matchstr(getline(l:lnum), '^\s\+')
        endif
        if getline(l:lnum) =~# '^\s\+:emphasize-lines:'
            let l:emph_line = l:lnum
        endif
        let l:lnum += 1
    endwhile

    " Content starts at the first non-blank line after the options
    while l:lnum <= line('$') && getline(l:lnum) =~# '^\s*$'
        let l:lnum += 1
    endwhile
    let l:content_start = l:lnum
    if l:end_line < l:content_start
        echo "Selection is not inside the code-block content"
        return
    endif
    if empty(l:opt_indent)
        let l:opt_indent = matchstr(getline(l:content_start), '^\s\+')
        if empty(l:opt_indent)
            let l:opt_indent = matchstr(getline(l:directive), '^\s*') . '    '
        endif
    endif

    " Line numbers relative to the code-block content (1-based)
    let l:first = max([l:start_line, l:content_start]) - l:content_start + 1
    let l:last  = l:end_line - l:content_start + 1

    let l:old_spec = l:emph_line
                \ ? matchstr(getline(l:emph_line), ':emphasize-lines:\s*\zs.*') : ''
    let l:nums = s:ParseLineSpec(l:old_spec . ',' . l:first . '-' . l:last)
    let l:spec = s:FormatLineSpec(l:nums)

    if l:emph_line
        call setline(l:emph_line, l:opt_indent . ':emphasize-lines: ' . l:spec)
    else
        call append(l:directive, l:opt_indent . ':emphasize-lines: ' . l:spec)
    endif
    echo ":emphasize-lines: " . l:spec
endfunction

xnoremap <leader>hc :call SphinxEmphasizeLines()<CR>
