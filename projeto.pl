
 :- encoding(utf8).
% ist1117767 Pedro Sampaio Vaz
:- style_check(-discontiguous). % para nao se queixar descontinuidade da BD
:- set_prolog_flag(answer_write_options,[max_depth(0)]). % ver listas completas
:- ['codigoAuxiliar.pl']. % Ficheiro dado
:- ['bd_estudantes.pl']. % Ficheiro dado
:- ['listas_palavras.pl']. % Ficheiro dado
% O teu código deve começar na próxima linha

%------------------------------------------------------------------------------
% media/2
% Assinatura: media(+ListaValores:list(number), -Media:number)
% Descrição: Calcula a média aritmética de uma lista de números. Para lista
%            vazia, devolve 0 (cortando backtracking com !).
%------------------------------------------------------------------------------
media([],0):-!.
media(ListaValores,Media):- %media([1,2,3,4,5],S).
  sum_list(ListaValores, Sum),
  length(ListaValores, Comp),
  MediaNaoArredondada is Sum/Comp,
  arredonda(MediaNaoArredondada,Media).

%------------------------------------------------------------------------------
% mediaNotasPorIdade/3
% Assinatura: mediaNotasPorIdade(+IdadeMin:int, +IdadeMax:int, -Media:number)
% Descrição: Média das notas de exames de estudantes cuja idade está no
%            intervalo (IdadeMin, IdadeMax], inclusive no máximo.
%------------------------------------------------------------------------------
mediaNotasPorIdade(IdadeMin,IdadeMax,Media):-
  findall(Nota,
  (estudante(NumAluno,Idade,_),
   Idade>IdadeMin,
   Idade=<IdadeMax,
   exame(NumAluno,Nota)),
  Notas),
  media(Notas,Media).

%------------------------------------------------------------------------------
% freqPorGenero/2
% Assinatura: freqPorGenero(+Genero:atom, -MediaFreq:number)
% Descrição: Média das frequências (atividade) de todos os alunos do género
%            indicado.
%------------------------------------------------------------------------------
freqPorGenero(Genero,MediaFreq):-
  findall(Freq,
  (estudante(Aluno,_,Gen),
   Gen==Genero,
   atividade(Aluno,_,_,Freq)),
  Frequencias),
  media(Frequencias,MediaFreq).

%------------------------------------------------------------------------------
% alertaSaude/4
% Assinatura: alertaSaude(+HorasSono:int, +Exercicio:int, +SaudeMental:int, -ListaAlunos:list)
% Descrição: Lista alunos cuja saúde é fraca e cujos indicadores estão abaixo
%            dos limiares fornecidos (sono, exercício, saúde mental).
%------------------------------------------------------------------------------
alertaSaude(HorasSono,Exercicio,SaudeMental,ListaAlunos):-
  findall(Aluno,
  (saude(Aluno,Sono,fraca,Exerc,SaudeMent),
   Sono<HorasSono,
   Exerc<Exercicio,
   SaudeMent<SaudeMental),ListaAlunos).

%------------------------------------------------------------------------------
% probEcraNotasAltas/3
% Assinatura: probEcraNotasAltas(+HorasEcraModelo:int, +NotaModelo:number, -Probabilidade:number)
% Descrição: Probabilidade de um aluno com horas de ecrã > modelo ter nota
%            superior a NotaModelo.
%------------------------------------------------------------------------------
probEcraNotasAltas(HorasEcraModelo,NotaModelo,Probabilidade):-
  findall(Aluno,(atividade(Aluno,_,HorasEcra,_),HorasEcra>HorasEcraModelo),AlunosTodos),%lista B (DENOMINADOR)
  findall(Aluno,
  (member(Aluno,AlunosTodos),exame(Aluno,NotaAluno),
   NotaAluno>NotaModelo),
  AlunosNotasValidas),%lista alunos com nota acima de Nota
  length(AlunosNotasValidas,CasosValidos),
  length(AlunosTodos,CasosTotais),
  Prob is CasosValidos/CasosTotais,
  arredonda(Prob,Probabilidade).

%------------------------------------------------------------------------------
% subtraiValorDeLista/3
% Assinatura: subtraiValorDeLista(+Lista:list(number), +Valor:number, -Resultado:list(number))
% Descrição: Subtrai Valor a cada elemento da lista.
%------------------------------------------------------------------------------
subtraiValorDeLista([],_,[]).
subtraiValorDeLista([H|T],Valor,[Hnovo|Resultado]):-
  Hnovo is H-Valor,
  subtraiValorDeLista(T,Valor,Resultado).

%------------------------------------------------------------------------------
% somaQuadrados/2 e somaQuadradosAux/3
% Assinatura: somaQuadrados(+Lista:list(number), -Resultado:number)
% Descrição: Soma dos quadrados dos elementos da lista (versão com acumulador).
%------------------------------------------------------------------------------
somaQuadrados(L1,Resultado):-
somaQuadradosAux(L1,Resultado,0).
somaQuadradosAux([],Resultado,Resultado).
somaQuadradosAux([H|T],Resultado,Acc):-
  HH is H*H,
  Acc1 is Acc + HH,
  somaQuadradosAux(T, Resultado,Acc1).

%------------------------------------------------------------------------------
% produtoEscalar/3 e produtoEscalarAux/4
% Assinatura: produtoEscalar(+L1:list(number), +L2:list(number), -R:number)
% Descrição: Produto escalar de duas listas (mesmo comprimento).
%------------------------------------------------------------------------------
produtoEscalar(L1,L2,Resultado):-
  length(L1,T1),
  length(L2,T2),
  T1==T2,
  produtoEscalarAux(L1,L2,Resultado,0).
produtoEscalarAux([],[],Resultado,Resultado).
produtoEscalarAux([H1|T1],[H2|T2],Resultado,Acc):-
  Hnovo is H1*H2,
  Acc1 is Hnovo + Acc,
  produtoEscalarAux(T1,T2,Resultado,Acc1).

%------------------------------------------------------------------------------
% correlacao/3
% Assinatura: correlacao(+L1:list(number), +L2:list(number), -R:number)
% Descrição: Calcula a correlação de Pearson entre L1 e L2.
%------------------------------------------------------------------------------
correlacao(L1,L2,Resultado):-
% Numerador
  media(L1,MediaX),
  media(L2,MediaY),
  subtraiValorDeLista(L1,MediaX,L1subtraido),
  subtraiValorDeLista(L2,MediaY,L2subtraido),
  produtoEscalar(L1subtraido,L2subtraido,Numerador),
% Denominador
  % membro 1
  somaQuadrados(L1subtraido,L1subtraidoAoQuadrado),
  Membro1 is sqrt(L1subtraidoAoQuadrado),
  % membro 2
  somaQuadrados(L2subtraido,L2subtraidoAoQuadrado),
  Membro2 is sqrt(L2subtraidoAoQuadrado),
  Denominador is Membro1 * Membro2,
% Resultado
  Res is Numerador/Denominador,
  arredonda(Res,Resultado).

%%% Wordle --- PARTE 2

%------------------------------------------------------------------------------
% tamanho/2
% Assinatura: tamanho(+Palavra:atom|string, -Tamanho:int)
% Descrição: Devolve o número de caracteres de uma palavra.
%------------------------------------------------------------------------------
tamanho(Palavra,Tamanho):-
  string_chars(Palavra, ListaPalavra),
  length(ListaPalavra,Tamanho).

%------------------------------------------------------------------------------
% verificaECalcula/4
% Assinatura: verificaECalcula(+P1:atom, +P2:atom, -Chars1:list, -Chars2:list)
% Descrição: Converte palavras em listas de chars e verifica que têm o mesmo
%            comprimento (corta com ! se não).
%------------------------------------------------------------------------------
verificaECalcula(Palavra1, Palavra2, CaracteresPalavra1, CaracteresPalavra2) :-
  atom_chars(Palavra1, CaracteresPalavra1),
  %passa cada elemento para caracter na Palavra1
  atom_chars(Palavra2, CaracteresPalavra2),
  %passa cada elemento para caracter na Palavra2
  length(CaracteresPalavra1, T1),%dá o tamanho da Palavra1
  length(CaracteresPalavra2, T2),%dá o tamanho da Palavra1
  T1 = T2, !.%se os tamanhos da Palavra1 e Palavra2 forem diferentes falha

%------------------------------------------------------------------------------
% quantasN/3
% Assinatura: quantasN(+Id:int, +N:int, -Quantas:int)
% Descrição: Em lista_palavras(Id, Lista), conta quantas palavras têm tamanho N.
%------------------------------------------------------------------------------
quantasN(Id, N, Quantas):-
  lista_palavras(Id,Lista),
  findall(Palavra,(member(Palavra,Lista),tamanho(Palavra,N)),L),
  length(L,Quantas).

%------------------------------------------------------------------------------
% quantasC/3
% Assinatura: quantasC(+Id:int, +C:char, -Quantas:int)
% Descrição: Conta quantas palavras começam pela letra C.
%------------------------------------------------------------------------------
quantasC(Id, C, Quantas):-
  lista_palavras(Id,Lista),
  findall(Palavra,
  (member(Palavra,Lista),
   atom_string(Palavra, S),
   string_chars(S,[C|_])),
  L),
  length(L,Quantas).

%------------------------------------------------------------------------------
% apagaElemento/3
% Assinatura: apagaElemento(+Elemento, +Lista:list, -R:list)
% Descrição: Remove a primeira ocorrência de Elemento de Lista.
%------------------------------------------------------------------------------
apagaElemento(_,[],[]).
apagaElemento(Elemento, [H1|T1], [H1|R]):-
  Elemento \= H1,
  apagaElemento(Elemento,T1,R).
apagaElemento(Elemento, [H1|T1], T1):-
  Elemento = H1.

%------------------------------------------------------------------------------
% posicoesPalavra/2 e auxiliares
% Assinatura: posicoesPalavra(+Palavra:string, -Resultado:list((Char,Pos)))
% Descrição: Para cada carácter distinto da palavra, lista as posições onde ocorre.
%------------------------------------------------------------------------------
posicoesPalavra(Palavra, Resultado):-
  string_chars(Palavra,Str_Palavra),
  string_chars(Palavra,Str_palavra_fixa),
  sort(Str_Palavra,LSorted),
  posicoesPalavra(Str_palavra_fixa,Resultado,LSorted,[]).
posicoesPalavra(_,Resultado,[],Resultado).
posicoesPalavra(Palavra,Resultado,[H|T],Posicoes):-
  % Cs é a lista de caracteres da palavra (ex.: ['b','a','t','a','t','a'])
  % H é o carácter de interesse (ex.: a)
  findall(Pos, nth1(Pos, Palavra, H), Ps),
  formaPares(H, Ps, Pares),
  append(Posicoes,Pares,Pos),
  posicoesPalavra(Palavra,Resultado,T,Pos).

%------------------------------------------------------------------------------
% formaPares/3
% Assinatura: formaPares(+Char, +ListaPos:list(int), -Pares:list((Char,Pos)))
% Descrição: Constrói pares (Char,Pos) a partir da lista de posições.
%------------------------------------------------------------------------------
formaPares(_, [], []).
formaPares(H, [P|Ps], [(H,P)|R]) :-
  formaPares(H, Ps, R).

%------------------------------------------------------------------------------
% pista1/3 e pista1Aux/3
% Assinatura: pista1(+P1:atom, +P2:atom, -Pista:list(0/2))
% Descrição: Marca 2 onde as letras coincidem na mesma posição; 0 caso contrário.
%------------------------------------------------------------------------------
pista1(P1,P2,Pista):-
  verificaECalcula(P1, P2, Chr1, Chr2),
  pista1Aux(Chr1,Chr2,Pista).
pista1Aux([],[],[]).
pista1Aux([H1|T1],[H2|T2],[2|R]):-
  H1=H2,
  pista1Aux(T1,T2,R).
pista1Aux([H1|T1],[H2|T2],[0|R]):-
  H1\=H2,
  pista1Aux(T1,T2,R).

%------------------------------------------------------------------------------
% pista2/3 e pista2Aux/4
% Assinatura: pista2(+P1:atom, +P2:atom, -Pista:list(0/1/2))
% Descrição: 2 para letra certa no sítio certo; 1 se letra existe em P1 mas noutra
%            posição; 0 caso contrário. (Versão aproximada.)
%------------------------------------------------------------------------------
pista2(P1,P2,Pista):-
  verificaECalcula(P1, P2, Chr1, Chr2),
  pista2Aux(Chr1,Chr2,Chr1,Pista).
pista2Aux([],[],_,[]).
pista2Aux([H1|T1],[H2|T2],Chr1,[2|R]):-
  H1=H2,
  pista2Aux(T1,T2,Chr1,R).
pista2Aux([_|T1],[H2|T2],Chr1,[1|R]):-
  member(H2,Chr1),
  pista2Aux(T1,T2,Chr1,R).
pista2Aux([H1|T1],[H2|T2],Chr1,[0|R]):-
  H1\=H2,
  \+member(H2,Chr1),
  pista2Aux(T1,T2,Chr1,R).

%------------------------------------------------------------------------------
% apaga_na_pos/4
% Assinatura: apaga_na_pos(+Pos:int, +Lista:list, +N:int, -R:list)
% Descrição: Remove o elemento na posição N (1-based). Usa corte no caso base.
%------------------------------------------------------------------------------
% Apaga o elemento na posição N (1-based) de uma lista
apaga_na_pos(_, [], _, []).
apaga_na_pos(1, [_|T], 1, T) :- !.
apaga_na_pos(Pos, [H|T], N, [H|R]) :-
  Pos > 1, Pos1 is Pos - 1,
  apaga_na_pos(Pos1, T, N, R).

%------------------------------------------------------------------------------
% letras_Disponiveis/4 e auxiliares
% Assinatura: letras_Disponiveis(+Chr1, +Chr2, +P2s:list(0/2), -Pool:list(chars))
% Descrição: Calcula “pool” de letras de P1 ainda disponíveis após marcar 2’s.
%------------------------------------------------------------------------------
% Conta as letras de Palavra1 que sobraram depois de marcar os verdes.
letras_Disponiveis(Chr1, Chr2, P2s, Pool) :-
  letras_Disponiveis_aux(Chr1, Chr2, P2s, Chr1, Pool).
letras_Disponiveis_aux([], [], [], PoolIn, PoolIn).
letras_Disponiveis_aux([_|T1], [C2|T2], [P|TP], PoolIn, PoolOut) :-
  ( P =:= 2 ->
    %se a posicao for 2, apagamos o elemento da lista de letras disponiveis
    apagaElemento(C2, PoolIn, PoolNext)
  ;
    %A letra nao estava "certa" portanto as letras disponiveis nao mudam
    PoolNext = PoolIn
  ),
  letras_Disponiveis_aux(T1, T2, TP, PoolNext, PoolOut).
 %repete ate ver todos os 0's e 2's

%------------------------------------------------------------------------------
% pista_FINAL/5
% Assinatura: pista_FINAL(+Chr1, +Chr2, +P2s:list(0/2), +PoolIn:list, -Pista:list(0/1/2))
% Descrição: Monta pista final: mantém 2’s e decide 1/0 com base nas letras
%            disponíveis em Pool.
%------------------------------------------------------------------------------
% Monta a pista final (usa os 2's da pista1 e decide se as outras posições sao 0's ou 1's)
%pista_FINAL(Chr1, Chr2, P2s, Pool, Pista)
pista_FINAL([], [], [], _, []).
pista_FINAL([_|T1], [_|T2], [P|TP], PoolIn, [P|R]) :-
  P =:= 2, !,%verifica se a posicao é um 2
  pista_FINAL(T1, T2, TP, PoolIn, R).
pista_FINAL([_|T1], [C2|T2], [_|TP], PoolIn, [X|R]) :-
  ( member(C2, PoolIn) ->%C2 faz parte das letras disponiveis entao é 1
    X = 1,
    apagaElemento(C2, PoolIn, PoolNext)% tira C2 das letras disponiveis
  ;%C2 nao existe nas letras disponiveis por isso é 0
    X = 0,
    PoolNext = PoolIn
  ),
  pista_FINAL(T1, T2, TP, PoolNext, R).%repete ate ver os chrs todos

%------------------------------------------------------------------------------
% pista3/3
% Assinatura: pista3(+P1:atom, +P2:atom, -Pista:list(0/1/2))
% Descrição: Predicado principal que combina pista1, letras disponíveis e montagem
%            final para devolver a pista completa.
%------------------------------------------------------------------------------
% --- Predicado principal pista3 usando pista1 para os 2's ---
pista3(P1, P2, Pista) :-
  verificaECalcula(P1, P2, Chr1, Chr2),%devolve os caracteres de P1 e P2
  pista1(P1, P2, P2s),%devolve uma lista só com 0's e 2's
  letras_Disponiveis(Chr1, Chr2, P2s, Pool),%letras ainda disponíveis, tirámos os "2's"
  pista_FINAL(Chr1, Chr2, P2s, Pool, Pista).

%%% PARTE 3

%------------------------------------------------------------------------------
% completarLista/2
% Assinatura: completarLista(+L:list, -L7:list)
% Descrição: Garante lista de 7 posições, preenchendo com 'empty' à esquerda.
%------------------------------------------------------------------------------
% completa a lista de filmes a 7 posições, enchendo com 'empty'
completarLista(L, L) :- length(L, 7), !.
completarLista(L1, L) :-
  completarLista([empty|L1], L).

%------------------------------------------------------------------------------
% mesmo_dia/2
% Assinatura: mesmo_dia(+S1:int, +S2:int)
% Descrição: Verdadeiro se S1 e S2 pertencem ao mesmo dia (1..4) ou (5..7).
%------------------------------------------------------------------------------
% auxiliares: sessões do mesmo dia
mesmo_dia(S1, S2) :-
  ( S1 >= 1, S1 =< 4, S2 >= 1, S2 =< 4 );
  ( S1 >= 5, S1 =< 7, S2 >= 5, S2 =< 7 ).

%%% Restricoes

%------------------------------------------------------------------------------
% restricoes/2 (soPode)
% Assinatura: restricoes(+Programacao:list, +soPode(Filme,Sessao))
% Descrição: Força a colocar Filme na posição Sessao.
%------------------------------------------------------------------------------
% atribui Filme à posição Sessao
restricoes(Programacao, soPode(Filme, Sessao)) :-
  nth1(Sessao, Programacao, Filme).

%------------------------------------------------------------------------------
% restricoes/2 (nunca)
% Assinatura: restricoes(+Programacao:list, +nunca(Filme,Sessao))
% Descrição: Impede Filme de estar na posição Sessao.
%------------------------------------------------------------------------------
% garante que 'Filme' não está na posição 'Sessao'
restricoes(Programacao, nunca(Filme, Sessao)) :-
  nth1(Sessao, Programacao, X),
  X \= Filme.

%------------------------------------------------------------------------------
% restricoes/2 (seguido)
% Assinatura: restricoes(+Programacao:list, +seguido(F1,F2))
% Descrição: F2 imediatamente a seguir a F1 e no mesmo dia.
%------------------------------------------------------------------------------
% 'F2' deve ser visto, no mesmo dia, imediatamente a seguir a 'F1'
restricoes(Programacao, seguido(F1, F2)) :-
  nth1(Pos1, Programacao, F1),
  Pos2 is Pos1 + 1,
  nth1(Pos2, Programacao, F2),
  mesmo_dia(Pos1, Pos2).

%------------------------------------------------------------------------------
% restricoes/2 (naoSeguido)
% Assinatura: restricoes(+Programacao:list, +naoSeguido(F1,F2))
% Descrição: F1 e F2 não podem estar lado a lado no mesmo dia.
%------------------------------------------------------------------------------
% 'F1' e 'F2' não devem estar seguidos no mesmo dia
restricoes(Programacao, naoSeguido(F1, F2)) :-
  nth1(Pos1, Programacao, F1),
  nth1(Pos2, Programacao, F2),
  ( \+ mesmo_dia(Pos1, Pos2)
  ; abs(Pos1 - Pos2) > 1
  ).

%------------------------------------------------------------------------------
% restricoes/2 (antes)
% Assinatura: restricoes(+Programacao:list, +antes(F1,F2))
% Descrição: F1 ocorre antes de F2 (não necessariamente adjacentes).
%------------------------------------------------------------------------------
% 'F1' antes de 'F2' (não necessariamente imediatamente antes)
restricoes(Programacao, antes(F1, F2)) :-
  nth1(Pos1, Programacao, F1),
  nth1(Pos2, Programacao, F2),
  Pos1 < Pos2.

%------------------------------------------------------------------------------
% restricoes/2 (terror)
% Assinatura: restricoes(+Programacao:list, +terror(F))
% Descrição: Filmes de terror só nas sessões 3,4 ou 7.
%------------------------------------------------------------------------------
% filmes de terror só nas sessões 3, 4 ou 7 (>= 20h)
restricoes(Programacao, terror(F1)) :-
  nth1(Pos1, Programacao, F1),
  member(Pos1, [3,4,7]).

%------------------------------------------------------------------------------
% percorrerLista/2
% Assinatura: percorrerLista(+Restricoes:list, +Programacao:list)
% Descrição: Verifica uma a uma as restrições sobre a Programacao.
%------------------------------------------------------------------------------
% percorre todas as restrições
percorrerLista([], _).
percorrerLista([H|T], Programacao) :-
  restricoes(Programacao, H),
  percorrerLista(T, Programacao).

%%% ---------------- Deteção de inconsistências óbvias (pré-check) ----------------

%------------------------------------------------------------------------------
% inconsistente/1
% Assinatura: inconsistente(+Restrs:list)
% Descrição: Regras de poda/checagem precoce para detetar inconsistências nas
%            restrições antes da geração.
%------------------------------------------------------------------------------
inconsistente(Restrs) :-
  % seguido(_, F2) + soPode(F2, 1) => impossível (não há sessão 0; tem de ser mesmo dia)
  member(seguido(_, F2), Restrs),
  member(soPode(F2, S2), Restrs),
  S2 =:= 1, !.
inconsistente(Restrs) :-
  % seguido(_, F2) + soPode(F2, 5) => impossível (5 é início de dia; anterior é 4, dia diferente)
  member(seguido(_, F2), Restrs),
  member(soPode(F2, S2), Restrs),
  S2 =:= 5, !.
inconsistente(Restrs) :-
  % soPode(F,S) em conflito com nunca(F,S)
  member(soPode(F, S), Restrs),
  member(nunca(F, S), Restrs), !.
inconsistente(Restrs) :-
  % mesmo filme forçado para duas sessões diferentes
  member(soPode(F, S1), Restrs),
  member(soPode(F, S2), Restrs),
  S1 =\= S2, !.
inconsistente(Restrs) :-
  % duas 'soPode' para a MESMA sessão com filmes diferentes
  member(soPode(F1, S), Restrs),
  member(soPode(F2, S), Restrs),
  F1 \= F2, !.
inconsistente(Restrs) :-
  % terror(F) fixado numa sessão que não é {3,4,7}
  member(terror(F), Restrs),
  member(soPode(F, S), Restrs),
  \+ member(S, [3,4,7]), !.
inconsistente(Restrs) :-
  % contradição direta: seguido e naoSeguido
  ( member(seguido(A, B), Restrs), member(naoSeguido(A, B), Restrs)
  ; member(seguido(B, A), Restrs), member(naoSeguido(A, B), Restrs)
  ), !.
inconsistente(Restrs) :-
  % ciclo imediato: A seguido de B e B seguido de A
  member(seguido(A, B), Restrs),
  member(seguido(B, A), Restrs), !.

%%% ---------------- Geração com NEXTSTATES + poda precoce -----------------------

%------------------------------------------------------------------------------
% progValido/3
% Assinatura: progValido(+L7:list, +Restrs:list, -Prog:list)
% Descrição: Gera programação válida usando next-states, após aplicar fixos,
%            podas estruturais e verificação final.
%------------------------------------------------------------------------------
% progValido/3 (gera por nextstates e valida no fim)
progValido(L7, Restrs, Prog) :-
  % 1) constrói template de 7 posições e fixa 'soPode/2'
  fixa_SoPode(L7, Restrs, Template, SlotsLivres, Candidatos),
  % 2) poda estrutural: cada terror tem de ter, pelo menos, um slot {3,4,7} livre
  \+ ( member(terror(Ft), Restrs), member(Ft, Candidatos),
       \+ ( member(PosT, SlotsLivres), member(PosT, [3,4,7]) )
     ),
  % 3) preencher por nextstates (sem permutation/2)
  preencher_nextstates(SlotsLivres, Template, Candidatos, Restrs, Prog),
  % 4) verificação integral com o teu predicado
  percorrerLista(Restrs, Prog).

%------------------------------------------------------------------------------
% fixa_SoPode/5
% Assinatura: fixa_SoPode(+L7:list, +Restrs:list, -Template:list, -SlotsLivres:list(int), -Candidatos:list)
% Descrição: Cria template de 7 posições, fixa as ‘soPode’, devolve posições livres
%            e a lista de candidatos (filmes ainda por colocar).
%------------------------------------------------------------------------------
% constrói o template com os 'soPode', retorna slots livres e candidatos
fixa_SoPode(L7, Restrs, Template, SlotsLivres, Candidatos) :-
  length(Template, 7),
  findall((F,S), member(soPode(F,S), Restrs), ParesFS),
  fixa_sopode(ParesFS, Template),
  % filmes já fixos e candidatos (remove 1 a 1 do multiconjunto)
  findall(Fx, member(soPode(Fx,_), Restrs), Fixos),
  remove_fixos(L7, Fixos, Candidatos),
  % slots livres = posições ainda variáveis
  findall(Pos, (between(1,7,Pos), nth1(Pos, Template, X), var(X)), SlotsLivres).

%------------------------------------------------------------------------------
% fixa_sopode/2
% Assinatura: fixa_sopode(+ParesFS:list((Filme,Sessao)), +Template:list(var|filme))
% Descrição: Para cada (F,S), coloca F no índice S se livre; se já preenchido,
%            confirma que coincide (==).
%------------------------------------------------------------------------------
fixa_sopode([], _).
fixa_sopode([(F,S)|T], Template) :-
  nth1(S, Template, Cel),
  ( var(Cel) -> Cel = F % coloca se livre
  ; Cel == F % ou confirma se já coincide
  ),
  fixa_sopode(T, Template).

%------------------------------------------------------------------------------
% remove_fixos/3
% Assinatura: remove_fixos(+CandIn:list, +Fixos:list, -CandOut:list)
% Descrição: Remove uma ocorrência de cada filme fixado da lista de candidatos.
%------------------------------------------------------------------------------
remove_fixos(CandIn, [], CandIn).
remove_fixos(CandIn, [F|T], CandOut) :-
  select(F, CandIn, CandNext), % remove UMA ocorrência de F
  remove_fixos(CandNext, T, CandOut).

%------------------------------------------------------------------------------
% preencher_nextstates/5
% Assinatura: preencher_nextstates(+SlotsLivres:list(int), +Template:list, +Cands:list, +Restrs:list, -ProgFinal:list)
% Descrição: Geração incremental (next-states) colocando candidatos nos slots
%            livres, com poda local de restrições.
%------------------------------------------------------------------------------
% geração por nextstates: coloca candidatos nos slots livres com poda local
preencher_nextstates([], Template, [], _Restrs, Template).
preencher_nextstates(SlotsLivres, Template, Cands, Restrs, ProgFinal) :-
  % heurística simples: escolhe próximo slot (esquerda → direita)
  SlotsLivres = [Pos|SlotsTail],
  % escolhe um candidato e testa localmente (poda cedo)
  select(F, Cands, CandsRestantes),
  ok_colocar_local(F, Pos, Template, Restrs),
  % coloca e prossegue
  nth1(Pos, Template, Cel), var(Cel), Cel = F,
  preencher_nextstates(SlotsTail, Template, CandsRestantes, Restrs, ProgFinal).

%------------------------------------------------------------------------------
% ok_colocar_local/4
% Assinatura: ok_colocar_local(+F, +Pos:int, +Prog:list, +Restrs:list)
% Descrição: Poda local: valida ‘nunca’, ‘terror’, ‘seguido’, ‘naoSeguido’ e
%            ‘antes’ parcialmente antes de colocar F em Pos.
%------------------------------------------------------------------------------
% ---- Poda local no momento de colocar F em Pos ----
ok_colocar_local(F, Pos, Prog, Restrs) :-
  % nunca(F, Pos)
  \+ member(nunca(F, Pos), Restrs),
  % terror(F) -> só {3,4,7}
  ( member(terror(F), Restrs) -> member(Pos, [3,4,7]) ; true ),
  % seguido/2:
  % - líder não pode ir para 4/7 (fim do dia)
  % - seguidor só é válido se o líder estiver à esquerda, no mesmo dia
  ok_seguidos(F, Pos, Prog, Restrs),
  % naoSeguido/2 com vizinho da esquerda já colocado (se existir)
  ok_nao_seguidos(F, Pos, Prog, Restrs),
  % antes/2 parcial (se o outro já estiver colocado, respeita ordem)
  ok_antes_parcial(F, Pos, Prog, Restrs).

%------------------------------------------------------------------------------
% ok_seguidos/4
% Assinatura: ok_seguidos(+F, +Pos:int, +Prog:list, +Restrs:list)
% Descrição: Verificações locais específicas para ‘seguido/2’ (líder/seguidor).
%------------------------------------------------------------------------------
ok_seguidos(F, Pos, Prog, Restrs) :-
  % F como líder: não pode 4/7
  ( member(seguido(F, _Seg), Restrs) -> \+ member(Pos, [4,7]) ; true ),
  % F como seguidor: precisa do líder imediatamente à esquerda, no mesmo dia
  ( member(seguido(Lider, F), Restrs) ->
    Pos > 1,
    PosEsq is Pos - 1,
    nth1(PosEsq, Prog, Esq),
    nonvar(Esq), Esq == Lider,
    mesmo_dia(PosEsq, Pos)
  ; true ).

%------------------------------------------------------------------------------
% ok_nao_seguidos/4
% Assinatura: ok_nao_seguidos(+F, +Pos:int, +Prog:list, +Restrs:list)
% Descrição: Garante localmente que F não viola ‘naoSeguido’ com vizinho à esquerda.
%------------------------------------------------------------------------------
ok_nao_seguidos(F, Pos, Prog, Restrs) :-
  ( Pos > 1 ->
    PosEsq is Pos - 1,
    nth1(PosEsq, Prog, Esq),
    ( nonvar(Esq) ->
      \+ ( member(naoSeguido(F, Esq), Restrs), mesmo_dia(Pos, PosEsq) ),
      \+ ( member(naoSeguido(Esq, F), Restrs), mesmo_dia(Pos, PosEsq) )
    ; true )
  ; true ).

%------------------------------------------------------------------------------
% ok_antes_parcial/4
% Assinatura: ok_antes_parcial(+F, +Pos:int, +Prog:list, +Restrs:list)
% Descrição: Verifica parcialmente ‘antes/2’ considerando itens já colocados.
%------------------------------------------------------------------------------
ok_antes_parcial(F, Pos, Prog, Restrs) :-
  \+ ( member(antes(A, B), Restrs),
  ( (F == B, colocado(A, Prog, PosA), PosA >= Pos)
  ; (F == A, colocado(B, Prog, PosB), PosB =< Pos)
  )
  ).

%------------------------------------------------------------------------------
% colocado/3
% Assinatura: colocado(+F, +Prog:list, -Pos:int)
% Descrição: Verdadeiro se F já está colocado em Prog na posição Pos.
%------------------------------------------------------------------------------
colocado(F, Prog, Pos) :-
  nth1(Pos, Prog, X),
  nonvar(X),
  X == F.

%------------------------------------------------------------------------------
% maratonaFilmes/3
% Assinatura: maratonaFilmes(+ListaFilmes:list, +ListaRestricoes:list, -Programacao:list|[])
% Descrição: Gera todas as programações válidas (ordenadas) ou [] se as
%            restrições forem inconsistentes.
%------------------------------------------------------------------------------
% Gera todas as programações válidas; se inconsistente à partida, devolve []
maratonaFilmes(ListaFilmes, ListaRestricoes, Programacao) :-
  ( inconsistente(ListaRestricoes)%se tiver uma contradicao nas restricoes devolve []
  -> Programacao = []
  ; completarLista(ListaFilmes, L7),%garante que a lista tem 7 elementos
    setof(Prog, progValido(L7, ListaRestricoes, Prog), Programacao), !
  ).
maratonaFilmes(_, _, []).
