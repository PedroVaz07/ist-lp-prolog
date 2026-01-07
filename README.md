# Projeto de Prolog — Lógica para Programação

Projeto da cadeira **Lógica para Programação (LP)** da Licenciatura em Engenharia Informática e de Computadores (LEIC-A), Instituto Superior Técnico.

| | |
|---|---|
| **Semestre** | 1.º semestre de 2025/2026 |
| **Data de entrega** | 7 de janeiro de 2026 |
| **Autor** | Pedro Sampaio Vaz (projeto individual) |
| **Linguagem** | Prolog (SWI-Prolog) |

O projeto tem três partes independentes, todas resolvidas em [`projeto.pl`](projeto.pl).

## Parte 1 — Bases de conhecimento

Consultas sobre uma base de dados de estudantes (`bd_estudantes.pl`): médias de notas por idade, frequências por género, alertas e **correlação** entre variáveis (por exemplo, tempo de ecrã e notas), implementada com predicados auxiliares para somas de quadrados e produto escalar.

## Parte 2 — Jogo de palavras

Um jogo de adivinhar palavras parecido com o *Wordle*: dada a palavra mistério e um palpite, o programa calcula a **pista** para cada letra (certa no sítio certo, existe noutra posição ou não existe), tendo em conta letras repetidas. O ficheiro `jogar.pl` permite jogar no terminal com as listas de `listas_palavras.pl`.

## Parte 3 — Programação de sessões com restrições

Geração de uma **programação semanal de filmes** (7 sessões) que respeita restrições como `soPode`, `nunca`, `seguido`, `naoSeguido`, `antes` e `terror`. A procura usa geração de estados com **poda antecipada** para descartar cedo programações impossíveis.

## Como executar

```bash
swipl projeto.pl
?- [testes_publicos].
?- run_tests.
```

## Ficheiros

| Ficheiro | Origem |
|---|---|
| `projeto.pl` | Solução (código do autor) |
| `codigoAuxiliar.pl`, `bd_estudantes.pl`, `listas_palavras.pl`, `jogar.pl`, `testes_publicos.plt` | Fornecidos pelo corpo docente |
| `enunciado/enunciado.pdf` | Enunciado do projeto |
