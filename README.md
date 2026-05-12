# AVL Tree em Zig

## O que é uma AVL Tree?

Imagina que você tem uma pilha de livros e quer achar um livro pelo número da página. Se você jogar os livros aleatoriamente, vai ter que olhar um por um. Mas se você organizar assim:

```
        50
       /  \
      20   70
     /  \
    10   30
```

Você olha pro número do meio (50), decide se vai pra esquerda (menor) ou direita (maior), e repete. Em vez de olhar 100 livros, você chega no que quer em 7 passos. Isso é uma árvore binária de busca.

O problema é que se você inserir os livros em ordem (1, 2, 3, 4, 5...), a árvore vira uma lista torta:

```
1
 \
  2
   \
    3
     \
      4
```

Aí não tem vantagem nenhuma. A AVL Tree resolve isso: toda vez que você insere ou remove um nó, ela se auto-balanceia girando os galhos pra manter a altura baixa. O nome vem dos inventores, Adelson-Velsky e Landis, que publicaram isso em 1962.

A regra dela é simples: em qualquer nó, a diferença de altura entre a subárvore da esquerda e da direita não pode passar de 1. Se passar, ela gira.

---

## A solução

Três arquivos:

**`src/avl.zig`** — a árvore em si. Tem um `Node` com chave, altura, filho esquerdo e direito. As funções internas (`put`, `del`, `fix`, `rotateLeft`, `rotateRight`) não são exportadas — quem usa a biblioteca só vê o `Tree`.

**`src/root.zig`** — ponto de entrada da biblioteca. Re-exporta o `Tree` e tem os testes.

**`src/main.zig`** — exemplo rodável. Insere uns números, faz buscas, remove dois e mostra o resultado.

A API pública do `Tree`:

```zig
var tree = Tree.init(allocator);
defer tree.deinit();

try tree.insert(42);
tree.remove(42);
tree.has(42);   // false
tree.height();  // altura atual da árvore
```

---

## Build.zig

Zig não tem um sistema de build separado tipo Makefile ou npm. O `build.zig` **é** o sistema de build, escrito em Zig mesmo.

Quando você roda `zig build`, o compilador executa o `build.zig` como um programa normal. Esse programa monta um grafo de tarefas (compilar, linkar, copiar binário, rodar testes) e o runner do Zig executa esse grafo em paralelo onde possível.

No nosso `build.zig` acontecem três coisas:

**1. Define o módulo da biblioteca**

```zig
const mod = b.addModule("avl_tree_poc", .{
    .root_source_file = b.path("src/root.zig"),
    ...
});
```

Isso cria um módulo chamado `avl_tree_poc` que qualquer executável pode importar com `@import("avl_tree_poc")`.

**2. Define o executável de exemplo**

```zig
const exe = b.addExecutable(.{ ... });
```

O executável (`main.zig`) importa o módulo acima. O `b.installArtifact(exe)` faz o binário aparecer em `zig-out/bin/` quando você roda `zig build`.

**3. Define os steps de teste**

```zig
const test_step = b.step("test", "Run tests");
```

`zig build test` executa os testes do módulo e do executável. Sem esse step, `zig build test` não faria nada.

Resumindo, daria pra rodar direto com `zig run src/main.zig` para um arquivo simples, mas o `build.zig` entra quando você tem múltiplos módulos, quer separar biblioteca de executável, ou precisa de steps nomeados (`run`, `test`). É tipo um `Makefile` mas sem sintaxe de 1976.

---

## Comandos para rodar

```sh
zig run src/main.zig   # executa o exemplo
zig test src/root.zig  # roda os 7 testes
```

O `build.zig` ainda funciona se quiser usar (`zig build run`, `zig build test`), mas não é necessário.
