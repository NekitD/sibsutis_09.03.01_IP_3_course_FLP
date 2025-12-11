:- use_module(library(readutil)), use_module(library(lists)).

% 1) Текстовый файл состоит из нескольких строк, длина каждой из которых
% меньше 80. Выровняйте строки текста по ширине (равномерным внесением
% дополнительных пробелов между словами). Длины новых строк должны быть
% равны 80. Сформируйте новый файл
justify:-
    open('C:/Users/Danik/Desktop/STUDY_SIBSUTIS_DOROGIN/FaLP/Лаба4/input1.txt', read, InF),
    open('C:/Users/Danik/Desktop/STUDY_SIBSUTIS_DOROGIN/FaLP/Лаба4/output1.txt', write, OutF),
    read_line_to_string(InF, Str),
    edit_lines(InF, OutF, Str),
    close(InF),
    close(OutF).

% Рекурсия до конца файла(строгая) берем строку, разбиваем по пробелам и
% отправляем на выравнивание, затем записываем в файл(в строковом
% формате) и берем новую.
edit_lines(_, _, end_of_file):-!.
edit_lines(InF, OutF, Str):-
    split_string(Str, " ", "", Words),
    just_line(Words, 80, Just),
    format(OutF, "~s~n", [Just]),
    read_line_to_string(InF, NextStr),
    edit_lines(InF, OutF, NextStr).

just_line(Words, Max, JustLine):-
    atomic_list_concat(Words, '', JoinStr), %объединяем слова без пробелов в строку
    string_length(JoinStr, WordsLength),
    Spaces is Max - WordsLength, %сколько пробелов нехватает до 80
    count_words(Words, 0, CountWords),
    Gaps is max(CountWords - 1, 1), %пропуски между словами, с учетом если слово одно
%узнаем целое и остаток пробелов(по промежуткам между словами)
    IntS is Spaces // Gaps,
    RemS is Spaces mod Gaps,
    spaces_list(Gaps, IntS, SpaceList), %список пробелов
    add_remainder(SpaceList, RemS, FinalSpaceList), %добавление в список пробелов остатка
    merge_lists(Words, FinalSpaceList, StrList), %слияние слов и пробелов
    atomic_list_concat(StrList, JustLine). %в строку

%подсчет слов
count_words([], C, C).
count_words([_|Tail], C, Count):-
    C1 is C + 1,
    count_words(Tail, C1, Count).

%Создание списка из пробелов
spaces_list(0, _, []):-!. %когда элементов 0
spaces_list(N, Len, [Sp|Rest]):- %N - колво элементов и Len - длина элемента(из пробелов)
    N > 0,
    spaces_string(Len, Sp), %"заполняем" элемент пробелами(пока только целой частью)
    N1 is N - 1,
    spaces_list(N1, Len, Rest).

%просто добавляем пробелы пока требуемое количество не кончится
spaces_string(0, ""):-!. %когда длина 0
spaces_string(Len, SpaceStr):-
    Len > 0,
    Len1 is Len - 1,
    spaces_string(Len1, Rest),
    string_concat(" ", Rest, SpaceStr). %возвращаем троку пробелов

%добавляем (распределяем) остаток пробелов
add_remainder([], 0, []):-!. %когда кончился список пробеловmerge
add_remainder([H|T], N, [FH|FT]):-
    N > 0, !, %отсечение рек.вызова ниже в случае истины
    string_concat(" ", H, FH),
    N1 is N - 1,
    add_remainder(T, N1, FT).
add_remainder(T, _, T). % когда список еще не пустой, а остаток пробелов кончился

%слияние с чередованием слов и пробелов
merge_lists([], [], []).
merge_lists([HW], [], [HW]). %т к пробелов на 1 меньше(промежутки = элем -1), то вставляем просто слово.
merge_lists([HW|TW], [HS|HT], [HW,HS|Rest]):- %W - words, S - spaces
    merge_lists(TW, HT, Rest).

% ------------------------------------------------------------------------------------------------------------------------------------------------------------------
% ------------------------------------------------------------------------------------------------------------------------------------------------------------------
% 2) Найдите в файле все слова максимальной длины. Сформируйте новый
% файл из найденных слов.
process:-
    open('C:/Users/Danik/Desktop/STUDY_SIBSUTIS_DOROGIN/FaLP/Лаба4/input.txt', read, F),
    read_stream_to_codes(F, L), %получаем список кодов символов(из всего файла)
    close(F),
    string_chars(Str, L), %преобразуем список символов в строку
%разбиваем строку на слова с разделителями
    split_string(Str, " \n\t\r,.?!-:;\"\'()[]{}", "", Words),
    find_max(Words, 0, Max),
% слово Х принадлежит списку Words и длина равна максимальной -
% записываем в Lmax
    findall(X, (member(X, Words), string_length(X, Max)), Lmax),
    open('C:/Users/Danik/Desktop/STUDY_SIBSUTIS_DOROGIN/FaLP/Лаба4/output.txt', write, OutF),
    write_words(OutF, Lmax),
    close(OutF).

%связываем 2 и 3 аргументы, чтобы вернуть через обратную рекурсию Max
%просто идем по списку слов и сравниваем текущий и новый max
find_max([], Max, Max).
find_max([Head|Tail], Cur, Max):-
    string_length(Head, L),
    L > Cur,
    NewCur = L,
    find_max(Tail, NewCur, Max).
%если меньше или равен - то не меняем
find_max([Head|Tail], Cur, Max):-
    string_length(Head, L),
    L =< Cur,
    find_max(Tail, Cur, Max).

%Идем по списку слов и записываем голову в файл + перенос строки
write_words(_, []).
write_words(OutF, [Head|Tail]):-
    format(OutF, "~w~n", [Head]),
    write_words(OutF, Tail).






