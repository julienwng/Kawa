
(* The type of tokens. *)

type token = 
  | WHILE
  | VIRG
  | TRUE
  | THIS
  | SUPEQ
  | SUP
  | STAR
  | SEMI
  | RPAR
  | REM
  | PRINT
  | PLUS
  | OR
  | NOT
  | NEW
  | MINUS
  | MAIN
  | LPAR
  | INT of (int)
  | INFEQ
  | INF
  | IF
  | IDENT of (string)
  | FALSE
  | EQ
  | EOF
  | END
  | ELSE
  | DOT
  | DIV
  | DIFF
  | BEGIN
  | ASSIGN
  | AND

(* This exception is raised by the monolithic API functions. *)

exception Error

(* The monolithic API. *)

val program: (Lexing.lexbuf -> token) -> Lexing.lexbuf -> (Kawa.program)
