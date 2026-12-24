local unwrap = dofile('nvim/lua/markdown_unwrap.lua')
local count = 0
local function lines(text) return vim.split(text, '\n', { plain = true }) end
local function check(name, input, expected)
  local actual = unwrap.unwrap(lines(input))
  assert(vim.deep_equal(actual, lines(expected)), name .. '\n' .. vim.inspect(actual))
  assert(vim.deep_equal(unwrap.unwrap(actual), actual), name .. ': not idempotent')
  count = count + 1
end

check('inline starts', 'Prose\n`code`, **bold**,\n[link](https://example.com),\n(parentheses), Unicode\néclair.',
  'Prose `code`, **bold**, [link](https://example.com), (parentheses), Unicode éclair.')
check('lists', '- First\n  Uppercase\n  `code`\n- Second\n  continuation\n\n1. Ordered\n   continuation\n2) Alternate\n   continuation\n+ [x] Task\n  continuation',
  '- First Uppercase `code`\n- Second continuation\n\n1. Ordered continuation\n2) Alternate continuation\n+ [x] Task continuation')
check('nested lists', '- Parent\n  continued\n  - Child\n    continued\n\n    Another paragraph\n    continued\n- Sibling',
  '- Parent continued\n  - Child continued\n\n    Another paragraph continued\n- Sibling')
check('quotes', '> First\n> second\n>\n> - List\n>   continuation\n>   > Nested\n>   > continuation',
  '> First second\n>\n> - List continuation\n>   > Nested continuation')
check('lazy quotes', '> First\ncontinuation\n\nOther\nparagraph', '> First continuation\n\nOther paragraph')
check('hard breaks', 'One  \nTwo\nthree\\\nFour\nfive', 'One  \nTwo three\\\nFour five')
check('escaped slash', 'One\\\\\nTwo', 'One\\\\ Two')
check('quote hard break', '> One  \n> Two\n> three', '> One  \n> Two three')
check('split links and code', 'See [the long\nlink text](https://example.com)\nand `bin/rspec\nspec/a_spec.rb`.',
  'See [the long link text](https://example.com) and `bin/rspec spec/a_spec.rb`.')
check('bbcode blocks', '[quote="sam, post:1, topic:2"]\nquoted\ntext\n[/quote]\n\n[poll type=regular]\n* Yes\n* No\n[/poll]',
  '[quote="sam, post:1, topic:2"]\nquoted text\n[/quote]\n\n[poll type=regular]\n* Yes\n* No\n[/poll]')
check('zola shortcodes', '{% note() %}\nbody\ntext\n{% end %}\n\nText\n{{ resume_content() }}\nmore',
  '{% note() %}\nbody text\n{% end %}\n\nText\n{{ resume_content() }}\nmore')
check('crlf', 'One\r\ntwo\r', 'One two\r')

for name, input in pairs({
  fences = '````markdown\n```\nOne\nTwo\n```\n````\n\n~~~ruby\none\ntwo\n~~~',
  nested_code = '- Item\n\n      code\n      more code\n\n  ~~~\n  one\n  two\n  ~~~',
  indented_code = '    one\n    two\n\n\tthree\n\tfour',
  headings = '# Heading\n\nSetext\nheading\n======\n\nOther\nheading\n------',
  table = '| A | B |\n| --- | --- |\n| C | D |',
  html = '<div>\none\ntwo\n</div>\n\n<!--\none\ntwo\n-->',
  yaml = '---\ntitle: example\ndescription: prose\n---',
  toml = '+++\ntitle = "example"\ncount = 2\n+++',
  references = '[link]: https://example.com\n  "Some title"',
  thematic = 'One\n\n***\n\nTwo\n\n___',
  math = '$$\na = b\n+ c\n$$\n\n$$x$$\ny',
  details = '[details="Summary"]\n[/details]',
  empty = '',
}) do check(name, input, input) end

-- The user's partially unwrapped RFC: inline-code starts, indented lists,
-- and the entire Mermaid block must survive a second invocation.
local rfc_path = vim.env.UNWRAP_RFC
if rfc_path then
  local input = vim.fn.readfile(rfc_path)
  local output = unwrap.unwrap(input)
  local text = table.concat(output, '\n')
  assert(text:find('modules in `local%-modules`'), 'RFC inline-code continuation')
  assert(text:find('before proposing a production canary%. Keep signed'), 'RFC numbered list')
  local before = table.concat(input, '\n'):match('```mermaid.-```')
  assert(before and text:find(before, 1, true), 'RFC Mermaid changed')
  assert(vim.deep_equal(unwrap.unwrap(output), output), 'RFC not idempotent')
  count = count + 1
end

vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'One', 'two', '', '- Three', '  four' })
-- Separate the fixture setup from the command's undo transaction.
vim.cmd('let &undolevels = &undolevels')
unwrap.apply()
assert(vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), { 'One two', '', '- Three four' }))
vim.cmd('undo')
assert(vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), { 'One', 'two', '', '- Three', '  four' }))
print(string.format('%d Markdown cases passed; buffer update and single undo passed', count))
