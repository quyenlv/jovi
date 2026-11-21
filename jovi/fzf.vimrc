" bat (used by the :Tags/:Files preview) defaults to the dark
" "Monokai Extended" theme, which draws plain identifiers (e.g.
" struct members) in white -- unreadable on the light jovi
" background. Use a light theme; set BAT_THEME in the shell to override.
if empty($BAT_THEME)
    let $BAT_THEME = 'GitHub'
endif

" Filtered v:oldfiles and open buffers
command! Fmru call fzf#run({
\ 'source':  s:all_files(),
\ 'sink':    'edit',
\ 'options': '-m -x +s',
\ 'down':    '40%' })

function! s:all_files()
  return extend(
  \ filter(copy(v:oldfiles),
  \        "v:val !~ 'fugitive:\\|NERD_tree\\|^/tmp/\\|.git/'"),
  \ map(filter(range(1, bufnr('$')), 'buflisted(v:val)'), 'bufname(v:val)'))
endfunction

command! Fc call fzf#run({
\ 'source':  "git status -uno --short | awk '{print $2}' | xargs -r ls -1t",
\ 'sink':    'edit',
\ 'options': '-m -x +s',
\ 'down':    '40%' })

command! FC call fzf#run({
\ 'source':  "git diff $(git parent)... --name-only | xargs -r ls -1t",
\ 'sink':    'edit',
\ 'options': '-m -x +s',
\ 'down':    '40%' })

command! Fu call fzf#run({
\ 'source':  "git ls-files --others --exclude-standard | xargs -r ls -1t",
\ 'sink':    'edit',
\ 'options': '-m -x +s',
\ 'down':    '40%' })

command! -bang -nargs=? -complete=dir Files 
    \ call fzf#vim#files(<q-args>, fzf#vim#with_preview(), <bang>0)
