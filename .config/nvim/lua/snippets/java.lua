local ls = require "luasnip"
local s = ls.snippet
local i = ls.insert_node
local t = ls.text_node
local rep = require("luasnip.extras").rep
return {

  -- main class
  s("main", {
    t {
      "public class ",
    },
    i(1, "Main"),
    t { " {", "\tpublic static void main(String[] args) {", "\t\t" },
    i(2),
    t { "", "\t}", "}" },
  }),

  -- class
  s("class", {
    t "public class ",
    i(1, "ClassName"),
    t { " {", "\t" },
    i(2),
    t { "", "}" },
  }),

  -- method
  s("method", {
    t "public ",
    i(1, "void"),
    t " ",
    i(2, "methodName"),
    t "(",
    i(3),
    t { ") {", "\t" },
    i(4),
    t { "", "}" },
  }),

  -- for loop
  s("for", {
    t "for (int ",
    i(1, "i = 0"),
    t "; ",
    i(2, "i < n"),
    t "; ",
    i(3, "i++"),
    t { ") {", "\t" },
    i(4),
    t { "", "}" },
  }),

  -- print
  s("sout", {
    t "System.out.println(",
    i(1),
    t ");",
  }),

  -- try catch
  s("try", {
    t { "try {", "\t" },
    i(1),
    t { "", "} catch (Exception e) {", "\t" },
    i(2, "e.printStackTrace();"),
    t { "", "}" },
  }),
  -- ArrayList
  s("arr", {
    t "ArrayList<",
    i(1, "Integer"),
    t "> ",
    i(2, "list"),
    t " = new ArrayList<>();",
  }),

  -- LinkedList
  s("ll", {
    t "LinkedList<",
    i(1, "Integer"),
    t "> ",
    i(2, "list"),
    t " = new LinkedList<>();",
  }),

  -- HashMap
  s("hm", {
    t "HashMap<",
    i(1, "Integer"),
    t ", ",
    i(2, "Integer"),
    t "> ",
    i(3, "map"),
    t " = new HashMap<>();",
  }),

  -- TreeMap
  s("tm", {
    t "TreeMap<",
    i(1, "Integer"),
    t ", ",
    i(2, "Integer"),
    t "> ",
    i(3, "map"),
    t " = new TreeMap<>();",
  }),

  -- HashSet
  s("hs", {
    t "HashSet<",
    i(1, "Integer"),
    t "> ",
    i(2, "set"),
    t " = new HashSet<>();",
  }),

  -- TreeSet
  s("ts", {
    t "TreeSet<",
    i(1, "Integer"),
    t "> ",
    i(2, "set"),
    t " = new TreeSet<>();",
  }),

  -- Queue
  s("queue", {
    t "Queue<",
    i(1, "Integer"),
    t "> ",
    i(2, "q"),
    t " = new LinkedList<>();",
  }),

  -- Priority Queue
  s("pq", {
    t "PriorityQueue<",
    i(1, "Integer"),
    t "> ",
    i(2, "pq"),
    t " = new PriorityQueue<>();",
  }),

  -- Stack
  s("stack", {
    t "Stack<",
    i(1, "Integer"),
    t "> ",
    i(2, "stack"),
    t " = new Stack<>();",
  }),

  -- Deque
  s("deque", {
    t "Deque<",
    i(1, "Integer"),
    t "> ",
    i(2, "dq"),
    t " = new ArrayDeque<>();",
  }),

  -- StringBuilder
  s("sb", {
    t "StringBuilder ",
    i(1, "sb"),
    t " = new StringBuilder();",
  }),

  -- String declaration
  s("str", {
    t "String ",
    i(1, "str"),
    t ' = "";',
  }),

  -- Scanner
  s("sc", {
    t {
      "Scanner sc = new Scanner(System.in);",
    },
  }),

  -- BufferedReader
  s("br", {
    t {
      "BufferedReader br = new BufferedReader(new InputStreamReader(System.in));",
    },
  }),

  -- Object creation
  s("obj", {
    i(1, "ClassName"),
    t " ",
    i(2, "obj"),
    t " = new ",
    rep(1),
    t "();",
  }),

  -- Constructor
  s("cons", {
    t "public ",
    i(1, "ClassName"),
    t "(",
    i(2),
    t { ") {", "\t" },
    i(3),
    t { "", "}" },
  }),

  -- this keyword assignment
  s("this", {
    t "this.",
    i(1, "var"),
    t " = ",
    rep(1),
    t ";",
  }),

  -- Getter
  s("get", {
    t "public ",
    i(1, "int"),
    t " get",
    i(2, "Value"),
    t { "() {", "\treturn " },
    i(3, "value"),
    t { ";", "}" },
  }),

  -- Setter
  s("set", {
    t "public void set",
    i(1, "Value"),
    t "(",
    i(2, "int"),
    t " ",
    i(3, "value"),
    t { ") {", "\tthis." },
    rep(3),
    t " = ",
    rep(3),
    t { ";", "}" },
  }),

  -- if statement
  s("if", {
    t "if (",
    i(1),
    t { ") {", "\t" },
    i(2),
    t { "", "}" },
  }),

  -- if else
  s("ife", {
    t "if (",
    i(1),
    t { ") {", "\t" },
    i(2),
    t { "", "} else {", "\t" },
    i(3),
    t { "", "}" },
  }),

  -- while loop
  s("while", {
    t "while (",
    i(1),
    t { ") {", "\t" },
    i(2),
    t { "", "}" },
  }),

  -- do while
  s("dowhile", {
    t { "do {", "\t" },
    i(1),
    t { "", "} while (" },
    i(2),
    t ");",
  }),

  -- enhanced for loop
  s("foreach", {
    t "for (",
    i(1, "int"),
    t " ",
    i(2, "x"),
    t " : ",
    i(3, "arr"),
    t { ") {", "\t" },
    i(4),
    t { "", "}" },
  }),

  -- switch
  s("switch", {
    t "switch (",
    i(1),
    t { ") {", "\tcase " },
    i(2),
    t { ":", "\t\t" },
    i(3),
    t { "", "\t\tbreak;", "", "\tdefault:", "\t\tbreak;", "}" },
  }),

  -- Arrays.sort
  s("sort", {
    t "Arrays.sort(",
    i(1, "arr"),
    t ");",
  }),

  -- Arrays.toString
  s("atos", {
    t "Arrays.toString(",
    i(1, "arr"),
    t ")",
  }),

  -- comparator sort
  s("compsort", {
    t "Collections.sort(",
    i(1, "list"),
    t ", (a, b) -> ",
    i(2, "a - b"),
    t ");",
  }),

  -- binary search
  s("bs", {
    t "Collections.binarySearch(",
    i(1, "list"),
    t ", ",
    i(2, "target"),
    t ");",
  }),

  -- print arraylist
  s("plist", {
    t "System.out.println(",
    i(1, "list"),
    t ");",
  }),

  -- static method
  s("smethod", {
    t "public static ",
    i(1, "void"),
    t " ",
    i(2, "methodName"),
    t "(",
    i(3),
    t { ") {", "\t" },
    i(4),
    t { "", "}" },
  }),
}
