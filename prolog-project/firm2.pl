/*
 * firm2.pl - Knowledge base amendments for the firm (Part 2).
 *
 * Authors: Keith Ayeras, Elijem Timothy Jaso, Dave Predigua
 * CSCI 70 Prolog Project: Firm World, Second Version
 *
 * Load with:  [firm1]. [firm2].
 * Queries for Part 2 are in firmqry2.txt.
 */

/* ------------------------------------------------------------------
 * Facts
 * ------------------------------------------------------------------ */

% status(P, S): project P has status S (ongoing or completed).
status(proj1, completed).
status(proj2, completed).
status(proj3, ongoing).

% head(D, E): employee E is the head of department D.
head(marketing, mike).

/* ------------------------------------------------------------------
 * Rules
 * ------------------------------------------------------------------ */

% busy(D): department D has at least one employee, and all of its
% employees are assigned to projects.
busy(D) :- has_employees(D), \+ (works_in(E, D), \+ assigned(E, _)).

% efficient(E): employee E has at least one project assigned, and
% all of E's assigned projects are completed (not ongoing).
efficient(E) :- assigned(E, _), \+ (assigned(E, P), status(P, ongoing)).
