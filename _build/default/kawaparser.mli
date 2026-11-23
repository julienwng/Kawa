
(* The type of tokens. *)

type token = 
  | TRUE
  | STAR
  | SEMI
  | RPAR
  | REM
  | PRINT
  | PLUS
  | OPP
  | NOT
  | MINUS
  | MAIN
  | LPAR
  | INT of (int)
  | IF
  | IDENT of (string)
  | FALSE
  | EQ
  | EOF
  | END
  | ELSE
  | DIV
  | BEGIN
  | ASSIGN

(* This exception is raised by the monolithic API functions. *)

exception Error

(* The monolithic API. *)

val program: (Lexing.lexbuf -> token) -> Lexing.lexbuf -> (Kawa.program)
