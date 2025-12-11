:- dynamic toy/2.
:- use_module(library(readutil)).
:- use_module(library(lists)).

menu :-
    consult('C:/Users/Danik/Desktop/STUDY_SIBSUTIS_DOROGIN/FaLP/Лаба5/toys.txt'),
    repeat,
        writeln('\n------------------------'),
        writeln('1 - Get all records'),
        writeln('2 - Add records'),
        writeln('3 - Delete records'),
        writeln('4 - Assignment request (пока можно пропустить)'),
        writeln('5 - Exit'),
        writeln('------------------------\n'),
        write('Input command: '),
        read(Command),
        ( Command < 6 ->
            process(Command)
        ; writeln('Unknown command!'), fail ),
        Command = 5, !.

process(1) :-
    forall(toy(Name, cost(Price)),
           format("~w - ~w~n", [Name, Price])).


process(2) :-
    repeat,
        write('Input name (or stop): '),
        read(Name),
        ( Name == stop ->
            !
        ;
            write('Input price: '),
            read(Price),
            assertz(toy(Name, cost(Price))),
            fail
        ).

process(3) :-
    write('Input name: '),
    read(Name),
    ( retract(toy(Name, cost(_))) ->
        writeln('Deleted')
    ;
        writeln('Theres no such toy.')
    ).

process(4) :-
    findall(Price, toy(_, cost(Price)), Prices),
    max_list(Prices, MaxPrice),
    Border is MaxPrice - 100,
    findall(Name, (toy(Name, cost(P)), P >= Border), ExpensiveToys),
    writeln('Игрушки, которые не более чем на 100 рублей дешевле самой дорогой:'),
    forall(member(T, ExpensiveToys), writeln(T)).


process(5) :-
    open('C:/Users/Danik/Desktop/STUDY_SIBSUTIS_DOROGIN/FaLP/Лаба5/toys.txt', write, S),
    forall(toy(Name, cost(Price)),
           format(S, "toy(~w, cost(~w)).~n", [Name, Price])),
    close(S).







