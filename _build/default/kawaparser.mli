
(* The type of tokens. *)

type token = 
  | TRUE
  | SUPEQ
  | SUP
  | STAR
  | SEMI
  | RPAR
  | REM
  | PRINT
  | PLUS
  | OR
  | OPP
  | NOT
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
  | DIV
  | DIFF
  | BEGIN
  | ASSIGN
  | AND

(* This exception is raised by the monolithic API functions. *)

exception Error

(* The monolithic API. *)

val program: (Lexing.lexbuf -> token) -> Lexing.lexbuf -> (Kawa.program)
