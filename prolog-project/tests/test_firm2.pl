/*
 * test_firm2.pl - Tests for Part 2 (Member C):
 * firm2.pl facts, busy/1, efficient/1, non-interference with firm1.pl,
 * and firmqry2.txt items a-f.
 *
 * Authors: Keith Ayeras, Elijem Timothy Jaso, Dave Predigua
 * CSCI 70 Prolog Project: Firm World, Second Version
 *
 * Run from the prolog-project folder:
 *   swipl -q -g run_tests -t halt tests/test_firm2.pl
 * Exit code 0 = all tests passed.
 */

:- use_module(library(plunit)).
:- use_module(library(lists)).

/* ------------------------------------------------------------------
 * Load firm1.pl then firm2.pl, recording any warning or error.
 * ------------------------------------------------------------------ */

:- dynamic load_message/2.
:- dynamic loading_kb/0.
:- multifile user:message_hook/3.

user:message_hook(Term, Kind, _) :-
    loading_kb,
    memberchk(Kind, [warning, error]),
    assertz(load_message(Kind, Term)),
    fail.

project_file(Name, Path) :-
    source_file(project_file(_, _), ThisFile),
    file_directory_name(ThisFile, TestDir),
    file_directory_name(TestDir, ProjectDir),
    directory_file_path(ProjectDir, Name, Path).

:- project_file('firm1.pl', F1),
   project_file('firm2.pl', F2),
   assertz(loading_kb),
   consult(F1),
   consult(F2),
   retractall(loading_kb).

/* ------------------------------------------------------------------
 * Loading & non-interference with firm1.pl
 * ------------------------------------------------------------------ */

:- begin_tests(loading_part2).

test(no_warnings_or_errors_when_consulting_firm1_and_firm2) :-
    findall(K-T, load_message(K, T), Msgs),
    assertion(Msgs == []).

test(firm1_facts_intact_after_loading_firm2) :-
    findall(E, employee(E), Es),
    assertion(Es == [mike, mary, martha, john, josh, julia, jack]),
    findall(D, department(D), Ds),
    assertion(Ds == [production, sales, marketing, accounting]),
    findall(P, project(P), Ps),
    assertion(Ps == [proj1, proj2, proj3]),
    findall(E-D, works_in(E, D), Ws),
    length(Ws, 6),
    findall(E-P, assigned(E, P), As),
    length(As, 6).

:- end_tests(loading_part2).

/* ------------------------------------------------------------------
 * Part 2 facts: status/2 and head/2
 * ------------------------------------------------------------------ */

:- begin_tests(facts_part2).

test(status_exact) :-
    findall(P-S, status(P, S), Pairs),
    msort(Pairs, Sorted),
    assertion(Sorted == [proj1-completed, proj2-completed, proj3-ongoing]).

test(every_project_has_single_valid_status) :-
    forall(project(P),
           ( findall(S, status(P, S), Ss),
             length(Ss, 1),
             Ss = [S],
             memberchk(S, [ongoing, completed]) )).

test(status_uses_known_projects) :-
    forall(status(P, _), project(P)).

test(head_exact) :-
    findall(D-E, head(D, E), Pairs),
    assertion(Pairs == [marketing-mike]).

test(head_uses_known_department_and_employee) :-
    forall(head(D, E), (department(D), employee(E))).

test(all_part2_names_are_lowercase_atoms) :-
    forall(( member(G, [status(A, _), status(_, A), head(A, _), head(_, A)]),
             call(G) ),
           ( atom(A), atom_codes(A, [C|_]), code_type(C, lower) )).

:- end_tests(facts_part2).

/* ------------------------------------------------------------------
 * Part 2 rules: busy/1 and efficient/1
 * ------------------------------------------------------------------ */

:- begin_tests(rules_part2).

test(busy_marketing, [nondet]) :-
    busy(marketing).

test(busy_sales, [fail]) :-
    busy(sales).

test(busy_production, [fail]) :-
    busy(production).

test(busy_accounting_not_vacuously_true, [fail]) :-
    busy(accounting).

test(busy_unknown_department, [fail]) :-
    busy(finance).

test(busy_all_departments_exact) :-
    setof(D, busy(D), Ds),
    assertion(Ds == [marketing]).

test(efficient_martha, [nondet]) :-
    efficient(martha).

test(efficient_jack, [fail]) :-
    efficient(jack).

test(efficient_unassigned_employees_not_vacuously_true, [fail]) :-
    efficient(mike).

test(efficient_john_not_vacuously_true, [fail]) :-
    efficient(john).

test(efficient_all_employees_exact) :-
    setof(E, efficient(E), Es),
    assertion(Es == [josh, julia, martha, mary]).

:- end_tests(rules_part2).

/* ------------------------------------------------------------------
 * firmqry2.txt: read each query from the file, run it, and compare
 * the full list of answers with the expected answers for a-f.
 * ------------------------------------------------------------------ */

expected2(a, '% a. What is the status of proj3?', [['S'=ongoing]]).
expected2(b, '% b. Who is the head of the marketing department?', [['H'=mike]]).
expected2(c, '% c. Is the marketing department busy?', [[]]).
expected2(d, '% d. Is the sales department busy?', []).
expected2(e, '% e. Is jack efficient?', []).
expected2(f, '% f. Is martha efficient?', [[]]).

read_queries2(Queries) :-
    project_file('firmqry2.txt', F),
    setup_call_cleanup(open(F, read, S),
                       read_all2(S, Queries),
                       close(S)).

read_all2(S, Queries) :-
    read_term(S, T, [variable_names(Vs)]),
    (   T == end_of_file
    ->  Queries = []
    ;   Queries = [T-Vs | Rest],
        read_all2(S, Rest)
    ).

answers2(Query-Vs, Answers) :-
    findall(BoundVs,
            ( call(Query),
              exclude([_=V]>>var(V), Vs, BoundVs) ),
            Answers).

query_file_lines2(Lines) :-
    project_file('firmqry2.txt', F),
    read_file_to_string(F, Str, []),
    split_string(Str, "\n", "\r ", Lines).

:- begin_tests(firmqry2).

test(file_has_six_queries) :-
    read_queries2(Qs),
    length(Qs, N),
    assertion(N == 6).

test(each_query_labelled_with_its_question_in_order) :-
    query_file_lines2(Lines),
    findall(Q, expected2(_, Q, _), Questions),
    include([L]>>(sub_string(L, 0, 4, _, P),
                 member(P, ["% a.", "% b.", "% c.", "% d.", "% e.", "% f."])),
            Lines, Labels),
    maplist([A, S]>>atom_string(A, S), Questions, Labels).

test(query_answers_match_expected) :-
    read_queries2(Qs),
    findall(I-Ans, expected2(I, _, Ans), Expected),
    pairs_keys(Expected, Items),
    pairs_values(Expected, ExpectedAnswers),
    length(Qs, N), length(Items, N),
    maplist(answers2, Qs, Actual),
    forall(nth1(K, Items, Item),
           ( nth1(K, ExpectedAnswers, Exp),
             nth1(K, Actual, Act),
             assertion(Item-Act == Item-Exp) )).

test(yes_no_queries_answer_true_exactly_once) :-
    read_queries2(Qs),
    forall(( nth1(K, Qs, Q-[]),
             nth1(K, [a,b,c,d,e,f], Item),
             memberchk(Item, [c, f]) ),
           ( findall(x, call(Q), Xs), assertion(Xs == [x]) )).

:- end_tests(firmqry2).
