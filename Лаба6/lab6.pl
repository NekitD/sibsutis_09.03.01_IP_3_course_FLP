:- use_module(library(lists)).

%  I. Напишите рекурсивный предикат (все деревья должны выводиться в
%  графическом  виде:
%  1) Найдите максимальный элемент двоичного дерева.

show_tree(Tree):- show_tree(Tree, 0).
show_tree(nil, _):- !.
show_tree(tree(X, L, R), Space):- Space1 is Space+5,
    show_tree(R, Space1),
    tab(Space),
    writeln(X),
    show_tree(L, Space1).


search_max1(Tree):-search_max1(Tree, 0).
search_max1(tree(X, _, R), Max):- X > Max, search_max1(R, X).
search_max1(tree(X, _, R), Max):- X =< Max, search_max1(R, Max).
search_max1(nil, Max):- write("Метод 1(уход вправо): Max = "), writeln(Max),!.

search_max2(Tree):-search_max2(Tree, 0).
search_max2(tree(X, L, R), Max):- X > Max, search_max2(L, X), search_max2(R, X).
search_max2(tree(X, L, R), Max):- X =< Max, search_max2(L, Max), search_max2(R, Max).
search_max2(nil, Max):- write("Метод 2 (полный обход сверху-вниз): "), write("Max = "), writeln(Max).




goal_tree:- Tree=tree(5.00,
                 tree(4.00,
                      tree(2.00,
                           tree(1.00,
                                tree(0.5, nil, nil),
                                tree(1.44, nil, nil)
                               ),
                           tree(2.70,
                                tree(2.33, nil, nil),
                                tree(2.76, nil, nil)
                               )
                          ),
                      tree(4.5,
                           tree(4.20, nil, nil),
                           tree(4.80, nil, nil)
                          )
                     ),
                 tree(6.00,
                      tree(
                           5.40,
                           tree(5.10,
                                tree(5.05, nil, nil),
                                tree(5.23, nil, nil)
                               ),
                           tree(5.90,
                                tree(5.67, nil, nil),
                                tree(5.95, nil, nil)
                               )
                           ),
                      tree(8.00,
                           tree(7.00,
                                tree(6.85, nil, nil),
                                tree(7.55, nil, nil)
                               ),
                           tree(9.00,
                                tree(8.88, nil, nil),
                                tree(10.00, nil, nil)
                               )
                          )
                      )
                 ),
    show_tree(Tree),
    search_max1(Tree),
    search_max2(Tree),
    !.



%  II. Напишите рекурсивный предикат.
%  1) Сформируйте список из вершин взвешенного неориентированного графа,
%  к котороым существует путь заданной длины от указанной вершины.
%  Каждая вершина должна входить в результирующий список один раз.



get_vertexes(Graph, List):-  Graph =.. [_, Vertexes | _], List = Vertexes.
print_list([Head|Tail]):- write(Head), write(", "), print_list(Tail).
print_list([]):-!.


main_predicat(Graph, [Head|Tail], Vertex, Len, Acc, FList):-
    find_all_paths_len(Graph, Vertex, Head, PathList),
    find_len(PathList, Len, Count),
    Count > 0,
    append(Acc,[Head], NAcc),
    main_predicat(Graph, Tail, Vertex, Len, NAcc, FList).

main_predicat(Graph, [Head|Tail], Vertex, Len, Acc, FList):-
    find_all_paths_len(Graph, Vertex, Head, PathList),
    find_len(PathList, Len, Count),
    Count = 0,
    main_predicat(Graph, Tail, Vertex, Len, Acc, FList).

main_predicat(_, [], _, _, Acc, Acc).


edges_from_graph(Graph, Edges) :-
    Graph =.. [ _ | Args],
    Args = [ _ | EdgeTerms],
    include(is_edge_term, EdgeTerms, Edges).

is_edge_term(edge(_,_,_)).

edge_weight(Graph, A, B, W) :-
    edges_from_graph(Graph, Edges),
    member(edge(A, B, W), Edges).

edge_weight(Graph, A, B, W):-
    edges_from_graph(Graph, Edges),
    member(edge(B, A, W), Edges).

path_len(Graph, From, To, _, W) :-
    edge_weight(Graph, From, To, W).

path_len(Graph, From, To, Visited, Len) :-
    edge_weight(Graph, From, Next, W),
    Next \== To,
    \+ member(Next, Visited),
    path_len(Graph, Next, To, [Next|Visited], RestLen),
    Len is W + RestLen.

find_all_paths_len(Graph, From, To, Lengths) :-
    findall(Len, path_len(Graph, From, To, [From], Len), Lengths).


find_len([], _, 0).

find_len([Head|Tail], Len, Count):-
    Head =:= Len,
    find_len(Tail, Len, C1),
    Count is C1 + 1.

find_len([Head|Tail], Len, Count):-
    Head =\= Len,
    find_len(Tail, Len, Count).


goal_graph:- Graph = graph([a, b, c, d, e ,f ,g],
                          edge(a,b,3),
                          edge(a,e,7),
                          edge(a,d,8),
                          edge(b,c,2),
                          edge(b,e,3),
                          edge(c,e,5),
                          edge(c,d,6),
                          edge(c,f,2),
                          edge(e,f,1),
                          edge(d,g,2),
                          edge(e,g,9)
                          ),
    get_vertexes(Graph, Vertexes),
    print_list(Vertexes),
    writeln(""),
    write("Input vertex: "), read(Vert),
    write("Input path len: "), read(Len),
    main_predicat(Graph, Vertexes, Vert, Len,[], Flist),
    write("Список вершин, к которым существует путь из вершины "), write(Vert), write(" длины "), write(Len), writeln(":"),
    print_list(Flist),
    !.
