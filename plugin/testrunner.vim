if exists('g:loaded_testrunner')
  finish
endif

if !exists('g:testWindowWidth')
  let g:testWindowWidth = 80
endif

if !exists('g:testParams')
  let g:testParams = ""
endif

let g:loaded_testrunner = 1

function! RunTests() abort
  let l:file = expand('%')
  let l:ext  = expand('%:e')

  let l:tests = [
        \ ['_spec\.rb$',   'bundle exec rspec ' . g:testParams . ' %'],
        \ ['_test\.rb$',   'bin/rails test ' . g:testParams . ' %'],
        \ ['_spec\.js$',    'npm test ' . g:testParams . ' %'],
        \ ['test_.*\.py$', 'pytest -s -vv -x ' . g:testParams . ' %'],
        \ ['\.py$',        'pytest -s -vvv -x ' . g:testParams . ' tests/%:h/test_%:t'],
        \ ['\.rb$',        'bin/rails test ' . g:testParams . ' %:s?^app/?test/?:r_test.rb'],
        \ ]

  for [l:pattern, l:cmd] in l:tests
    if l:file =~ l:pattern
      return s:RunInTerminal(l:cmd)
    endif
  endfor
endfunction

function! s:RunInTerminal(cmd) abort
  execute g:testWindowWidth . ' vsp'
  execute 'ter! clear && ' . expandcmd(a:cmd)
  startinsert
endfunction

function! RunFocusedTest() abort
  let l:file = expand('%')

  " Ruby RSpec (focused on current line)
  if l:file =~# '_spec\.rb$'
    let l:specpath = l:file . ':' . line('.')
    echom "Running ... " . l:specpath
    return s:RunInTerminal('bin/rspec ' . g:testParams . ' ' . l:specpath)
  endif

  " Ruby Minitest (focused on current line)
  if l:file =~# '_test\.rb$'
    let l:specpath = l:file . ':' . line('.')
    echom "Running focused... " . l:specpath
    return s:RunInTerminal('rails test ' . g:testParams . ' ' . l:specpath)
  endif

  " Python unittest (focused on current function)
  if l:file =~# 'test_.*\.py$'
    " Get class name from file name (test_foo_bar.py → TestFooBar)
    let l:file_name = expand('%:t:r')
    let l:parts = split(l:file_name, '_')
    let l:class_name = join(map(l:parts, 'substitute(v:val, "^.", "\\u&", "")'), '')

    " Extract function name from current line
    let l:line_text = getline('.')
    let l:match = matchlist(l:line_text, '\vdef (\w+)\(')
    if empty(l:match)
      echom "No test function found on this line"
      return
    endif
    let l:function_name = l:match[1]

    let l:target = l:file . '::' . l:class_name . '::' . l:function_name
    echom "Running ... " . l:target
    return s:RunInTerminal('pytest -s ' . g:testParams . ' ' . l:target)
  endif

  echom "Focused tests are not supported for this filetype!"
endfunction

command! RunTests call RunTests()
command! RunFocusedTest call RunFocusedTest()

