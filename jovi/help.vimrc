" Help shown by :Jovi. A string is printed as-is; a [key, description]
" pair is printed with the key padded so every description lines up.
let s:jovi_help = [
      \ 'Happy using JOVI Vim configuration!!!',
      \ '',
      \ 'Useful commands:',
      \ [':GitGutterToggle', 'Toggle the git diff feature'],
      \ ['   ]h', 'Next hunk'],
      \ ['   [h', 'Previous hunk'],
      \ ['   <leader>hu', 'Undo an individual hunk'],
      \ ['   g:gitgutter_diff_base', "Compare against a branch: :let g:gitgutter_diff_base = 'master'"],
      \ '',
      \ ['<leader>tm', 'Toggle the table mode'],
      \ ['<leader>hc (visual)', 'Add selected lines to Sphinx :emphasize-lines:'],
      \ '',
      \ 'Highlighter:',
      \ ['   f<CR>', 'Set'],
      \ ['   f<BS>', 'Erase'],
      \ ['   f<C-L>', 'Clear'],
      \ ['   :Hi {pattern}', 'Manually set a pattern'],
      \ '',
      \ ['[# / ]#', 'Jump between branches of the current #if conditional block'],
      \ ['[[ / ]]', 'Jump to the opening brace of the current/next C function'],
      \ ]

function! s:JoviHelp() abort
  let l:width = 0
  for l:item in s:jovi_help
    if type(l:item) == type([])
      let l:width = max([l:width, strdisplaywidth(l:item[0])])
    endif
  endfor

  let l:lines = []
  for l:item in s:jovi_help
    if type(l:item) == type([])
      let l:pad = repeat(' ', l:width - strdisplaywidth(l:item[0]))
      call add(l:lines, l:item[0] . l:pad . '  - ' . l:item[1])
    else
      call add(l:lines, l:item)
    endif
  endfor
  echo join(l:lines, "\n")
endfunction

command! Jovi call s:JoviHelp()
