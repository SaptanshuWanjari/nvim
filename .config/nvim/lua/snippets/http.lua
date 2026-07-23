local ls = require "luasnip"
local s = ls.snippet
local i = ls.insert_node
local t = ls.text_node

return {

  -- base url variable
  s("base", {
    t {
      "@baseUrl = http://localhost:3000",
      "",
    },
  }),

  -- auth token variable
  s("token", {
    t {
      "@token = ",
    },
    i(1),
  }),

  -- GET
  s("get", {
    t "GET {{baseUrl}}/",
    i(1, "api"),
    t { "", "" },
  }),

  -- GET with auth
  s("geta", {
    t "GET {{baseUrl}}/",
    i(1, "api"),
    t {
      "",
      "Authorization: Bearer {{token}}",
      "",
    },
  }),

  -- POST
  s("post", {
    t "POST {{baseUrl}}/",
    i(1, "api"),
    t {
      "",
      "Content-Type: application/json",
      "",
      "{",
      '\t"',
    },
    i(2, "key"),
    t '": "',
    i(3, "value"),
    t {
      '"',
      "}",
    },
  }),

  -- PUT
  s("put", {
    t "PUT {{baseUrl}}/",
    i(1, "api"),
    t {
      "",
      "Content-Type: application/json",
      "",
      "{",
      '\t"',
    },
    i(2, "key"),
    t '": "',
    i(3, "value"),
    t {
      '"',
      "}",
    },
  }),

  -- PATCH
  s("patch", {
    t "PATCH {{baseUrl}}/",
    i(1, "api"),
    t {
      "",
      "Content-Type: application/json",
      "",
      "{",
      '\t"',
    },
    i(2, "key"),
    t '": "',
    i(3, "value"),
    t {
      '"',
      "}",
    },
  }),

  -- DELETE
  s("delete", {
    t "DELETE {{baseUrl}}/",
    i(1, "api"),
    t { "", "" },
  }),

  -- authenticated POST
  s("posta", {
    t "POST {{baseUrl}}/",
    i(1, "api"),
    t {
      "",
      "Authorization: Bearer {{token}}",
      "Content-Type: application/json",
      "",
      "{",
      '\t"',
    },
    i(2, "key"),
    t '": "',
    i(3, "value"),
    t {
      '"',
      "}",
    },
  }),

  -- route params
  s("id", {
    t "@id = ",
    i(1, "1"),
  }),

  -- GET by id
  s("getid", {
    t "GET {{baseUrl}}/",
    i(1, "api/users"),
    t "/{{id}}",
  }),

  -- login request
  s("login", {
    t {
      "POST {{baseUrl}}/api/auth/login",
      "Content-Type: application/json",
      "",
      "{",
      '\t"email": "",',
      '\t"password": ""',
      "}",
    },
  }),

  -- register request
  s("register", {
    t {
      "POST {{baseUrl}}/api/auth/register",
      "Content-Type: application/json",
      "",
      "{",
      '\t"name": "",',
      '\t"email": "",',
      '\t"password": ""',
      "}",
    },
  }),

  -- nextjs route handler test
  s("route", {
    t "GET {{baseUrl}}/api/",
    i(1, "users"),
    t { "", "" },
  }),

  -- pagination
  s("page", {
    t "GET {{baseUrl}}/",
    i(1, "api/users"),
    t "?page=1&limit=10",
  }),

  -- query params
  s("query", {
    t "GET {{baseUrl}}/",
    i(1, "api/search"),
    t "?q=",
    i(2, "test"),
  }),
}
