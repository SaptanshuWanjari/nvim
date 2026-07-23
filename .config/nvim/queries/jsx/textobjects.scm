; JSX Element
(jsx_element) @element.outer
(jsx_self_closing_element) @element.outer

(jsx_element
  .
  (jsx_opening_element)
  .
  (_)+ @element.inner
  .
  (jsx_closing_element))

; JSX Fragment
(jsx_fragment) @fragment.outer
(jsx_fragment
  (_)* @fragment.inner)

; JSX Expression
(jsx_expression) @expression.outer
(jsx_expression
  (_) @expression.inner)
