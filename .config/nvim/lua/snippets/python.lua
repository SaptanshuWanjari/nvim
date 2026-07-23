local ls = require("luasnip")
local s = ls.snippet
local i = ls.insert_node
local t = ls.text_node
local f = ls.function_node
local postfix = require("luasnip.extras.postfix").postfix

return {

  -- main guard
  s("main", {
    t({"if __name__ == \"__main__\":", "\t"}),
    i(1),
  }),

  -- function
  s("def", {
    t("def "), i(1, "func"), t("("), i(2), t({"):", "\t"}), i(3),
  }),

  -- class
  s("class", {
    t("class "), i(1, "ClassName"), t({":", "\tdef __init__(self, "}),
    i(2), t({"):", "\t\t"}), i(3),
  }),

  -- for loop
  s("for", {
    t("for "), i(1, "i"), t(" in "), i(2, "iterable"), t({":", "\t"}), i(3),
  }),

  -- try except
  s("try", {
    t({"try:", "\t"}), i(1),
    t({"", "except Exception as e:", "\t"}), i(2, "print(e)"),
  }),

  -- list comprehension
  s("lc", {
    t("["), i(1, "x"), t(" for "), i(2, "x"), t(" in "), i(3), t("]"),
  }),

  -- print debug
  s("pp", {
    t("print(f\""), i(1), t("={"), f(function(args) return args[1][1] end, {1}), t("}\")"),
  }),

  -- postfix completions
  postfix(".if", {
    f(function(_, parent)
      return "if " .. parent.snippet.env.POSTFIX_MATCH .. ":"
    end),
    t({ "", "\t" }),
    i(1, "pass"),
  }),

  postfix(".pr", {
    f(function(_, parent)
      return "print(" .. parent.snippet.env.POSTFIX_MATCH .. ")"
    end),
  }),

  postfix(".return", {
    f(function(_, parent)
      return "return " .. parent.snippet.env.POSTFIX_MATCH
    end),
  }),

  postfix(".len", {
    f(function(_, parent)
      return "len(" .. parent.snippet.env.POSTFIX_MATCH .. ")"
    end),
  }),

  postfix(".not", {
    f(function(_, parent)
      return "not " .. parent.snippet.env.POSTFIX_MATCH
    end),
  }),

  postfix(".match", {
    f(function(_, parent)
      return "match " .. parent.snippet.env.POSTFIX_MATCH .. ":"
    end),
    t({ "", "\tcase " }),
    i(1, "_"),
    t({ ":", "\t\t" }),
    i(2, "pass"),
  }),
}