:- use_module(library(readutil)), use_module(library(lists)).


start:-
    retractall(toy(_, _)),
    consult('toys.txt'),
    menu.


menu:-
    repeat,
    writeln("Меню:"),
    writeln("1 - Просмотр базы данных"),
    writeln("2 - Добавление записей"),
    writeln("3 - Удаление записей"),
    writeln("4 - Запрос наиболее дорогих игрушек"),
    writeln("5 - Выход"),
    write("Выбор пункта меню: "),
    read(N),
    member(N, [1, 2, 3, 4, 5]),
    process(N),
    N = 5, !.
process(5):- save_db('toys.txt').
process(1):- print_db, fail.
process(2):- add_toys, fail.
process(3):- delete_toys, fail.
process(4):- request_toys, fail.

save_db(File):-
    open(File, write, F),
    format(F, ':- dynamic toy/2.~n~n', []),
    findall(toy(Name, Price), toy(Name, Price), L),
    save_all(F, L),
    close(F).

save_all(_, []).
save_all(F, [toy(Name, Price)|T]):-
    format(F, 'toy(~q, ~q).~n', [Name, Price]),
    save_all(F, T).

print_db:-
    findall(toy(Name, Price), toy(Name, Price), L),
    print_list(L).

print_list([]).
print_list([toy(Name, Price)|Tail]):-
    format("Игрушка: ~w, Цена: ~w рублей~n", [Name, Price]),
    print_list(Tail).

add_toys:-
    writeln("Будете вводить новые данные? y/n"),
    read(A),
    ответ_add(A), !.

ответ_add(n):- !.
ответ_add(y):-
    запись,
    fail.
ответ_add(_):-
    add_toys.

запись:-
    writeln("Введите название игрушки в кавычках"),
    read(Name),
    writeln("Введите цену игрушки"),
    read(Price),
    assertz(toy(Name, Price)).

delete_toys:-
    writeln("Хотите удалить записи? y/n"),
    read(A),
    ответ_del(A), !.

ответ_del(n):- !.
ответ_del(y):-
    удаление,
    fail.
ответ_del(_):-
    delete_toys.

удаление:-
    writeln("Введите название игрушки для удаления в кавычках"),
    read(Name),
    retractall(toy(Name, _)).

request_toys:-
    max_price(Max),
    findall(toy(Name, Price), (toy(Name, Price), Price >= Max-100), TList),
    writeln("Игрушки с разницей максимальной цены не более 100 рублей:"),
    print_req_toys(TList).

max_price(Max):-
    findall(Price, toy(_, Price), PrL),
    max_in_list(PrL, 0, Max).

max_in_list([], Max, Max).
max_in_list([H|T], Current, Max):-
    H > Current,
    max_in_list(T, H, Max).
max_in_list([H|T], Current, Max):-
    H =< Current,
    max_in_list(T, Current, Max).

print_req_toys([]).
print_req_toys([toy(Name, Price)|Tail]):-
    format("Игрушка: ~w, Цена: ~w рублей~n", [Name, Price]),
    print_req_toys(Tail).
