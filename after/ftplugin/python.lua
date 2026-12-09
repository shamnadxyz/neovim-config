vim.bo.makeprg =
  "grep '.*:.*:'  < <(ruff check --output-format concise --color never 2>/dev/null;ty check --output-format concise --color never 2>/dev/null)"
