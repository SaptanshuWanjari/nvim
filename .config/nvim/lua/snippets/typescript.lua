local ls = require "luasnip"
local s = ls.snippet
local i = ls.insert_node
local t = ls.text_node
local f = ls.function_node
local postfix = require("luasnip.extras.postfix").postfix

return {

  -- async route GET
  s("get", {
    t "export async function GET() {",
    t { "", "\ttry {" },
    t { "", "\t\t" },
    i(1),
    t { "", "", "\t\treturn Response.json(" },
    i(2, "{}"),
    t { ");", "", "\t} catch (error) {", "\t\tconsole.error(error);" },
    t { "", '\t\treturn Response.json({ error: "Internal Server Error" }, { status: 500 });' },
    t { "", "\t}", "}" },
  }),

  -- async route POST
  s("post", {
    t "export async function POST(request: Request) {",
    t { "", "\ttry {" },
    t { "", "\t\tconst body = await request.json();" },
    t { "", "\t\t" },
    i(1),
    t { "", "", "\t\treturn Response.json(" },
    i(2, "{}"),
    t { ");", "", "\t} catch (error) {", "\t\tconsole.error(error);" },
    t { "", '\t\treturn Response.json({ error: "Internal Server Error" }, { status: 500 });' },
    t { "", "\t}", "}" },
  }),

  -- Next.js params type
  s("params", {
    t {
      "type Params = {",
      "\tparams: Promise<{",
      "\t\tid: string;",
      "\t}>;",
      "};",
    },
  }),

  -- slug params type
  s("slugparams", {
    t {
      "type Params = {",
      "\tparams: Promise<{",
      "\t\tslug: string;",
      "\t}>;",
      "};",
    },
  }),

  -- multiple params
  s("mparams", {
    t {
      "type Params = {",
      "\tparams: Promise<{",
      "\t\tid: string;",
      "\t\tslug: string;",
      "\t}>;",
      "};",
    },
  }),

  -- await params
  s("awaitparams", {
    t "const { ",
    i(1, "id"),
    t " } = await params;",
  }),

  -- route handler with params
  s("getparams", {
    t "export async function GET(request: Request, { params }: Params) {",
    t { "", "\tconst { " },
    i(1, "id"),
    t " } = await params;",
    t { "", "", "\treturn Response.json({" },
    t { "", "\t\t" },
    i(2, "id"),
    t { "", "\t});", "}" },
  }),

  -- success response
  s("resok", {
    t "return Response.json(",
    i(1, "{ success: true }"),
    t ");",
  }),

  -- created response
  s("res201", {
    t "return Response.json(",
    i(1, "{}"),
    t ", { status: 201 });",
  }),

  -- bad request
  s("res400", {
    t 'return Response.json({ error: "Bad Request" }, { status: 400 });',
  }),

  -- unauthorized
  s("res401", {
    t 'return Response.json({ error: "Unauthorized" }, { status: 401 });',
  }),

  -- forbidden
  s("res403", {
    t 'return Response.json({ error: "Forbidden" }, { status: 403 });',
  }),

  -- not found
  s("res404", {
    t 'return Response.json({ error: "Not Found" }, { status: 404 });',
  }),

  -- validation error
  s("res422", {
    t 'return Response.json({ error: "Validation Error" }, { status: 422 });',
  }),

  -- internal server error
  s("res500", {
    t 'return Response.json({ error: "Internal Server Error" }, { status: 500 });',
  }),

  -- zod object
  s("zobj", {
    t "const schema = z.object({",
    t { "", "\t" },
    i(1),
    t { "", "});" },
  }),

  -- zod parse body
  s("zparse", {
    t "const body = await request.json();",
    t { "", "const data = schema.parse(body);" },
  }),

  -- zod safeParse
  s("zsafe", {
    t "const body = await request.json();",
    t { "", "const result = schema.safeParse(body);" },
    t { "", "", "if (!result.success) {" },
    t { "", "\treturn Response.json(" },
    t { "", "\t\t{ error: result.error.flatten() }," },
    t { "", "\t\t{ status: 400 }" },
    t { "", "\t);", "}" },
  }),

  -- import zod
  s("zod", {
    t 'import { z } from "zod";',
  }),

  -- pagination search params
  s("pagination", {
    t "const { searchParams } = new URL(request.url);",
    t { "", 'const page = Number(searchParams.get("page") ?? "1");' },
    t { "", 'const limit = Number(searchParams.get("limit") ?? "10");' },
  }),

  -- search param
  s("searchp", {
    t "const { searchParams } = new URL(request.url);",
    t { "", "const " },
    i(1, "query"),
    t ' = searchParams.get("',
    i(2, "query"),
    t '");',
  }),

  -- try catch
  s("try", {
    t "try {",
    t { "", "\t" },
    i(1),
    t { "", "} catch (error) {" },
    t { "", "\tconsole.error(error);" },
    t { "", "}" },
  }),

  -- db null guard
  s("notfound", {
    t "if (!",
    i(1, "data"),
    t { ") {", '\treturn Response.json({ error: "Not Found" }, { status: 404 });', "}" },
  }),

  -- infer type from zod
  s("zinfer", {
    t "type ",
    i(1, "SchemaType"),
    t " = z.infer<typeof ",
    i(2, "schema"),
    t ">;",
  }),

  -- postfix completions
  postfix(".if", {
    f(function(_, parent)
      return "if (" .. parent.snippet.env.POSTFIX_MATCH .. ") {"
    end),
    t({ "", "\t" }),
    i(1),
    t({ "", "}" }),
  }),

  postfix(".log", {
    f(function(_, parent)
      return "console.log(" .. parent.snippet.env.POSTFIX_MATCH .. ");"
    end),
  }),

  postfix(".return", {
    f(function(_, parent)
      return "return " .. parent.snippet.env.POSTFIX_MATCH .. ";"
    end),
  }),

  postfix(".not", {
    f(function(_, parent)
      return "!" .. parent.snippet.env.POSTFIX_MATCH
    end),
  }),

  postfix(".const", {
    t("const "),
    i(1, "name"),
    f(function(_, parent)
      return " = " .. parent.snippet.env.POSTFIX_MATCH .. ";"
    end),
  }),

  postfix(".let", {
    t("let "),
    i(1, "name"),
    f(function(_, parent)
      return " = " .. parent.snippet.env.POSTFIX_MATCH .. ";"
    end),
  }),

  postfix(".forof", {
    t("for (const "),
    i(1, "item"),
    f(function(_, parent)
      return " of " .. parent.snippet.env.POSTFIX_MATCH .. ") {"
    end),
    t({ "", "\t" }),
    i(2),
    t({ "", "}" }),
  }),
}
