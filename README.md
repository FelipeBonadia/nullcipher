# NULL//CIPHER

Kit de ferramentas de cibersegurança que roda 100% no navegador, com visual de terminal hacker.

## Conceito do projeto

O NULL//CIPHER é um site educacional e defensivo para quem quer aprender e experimentar conceitos básicos de segurança da informação. Ele reúne em um só lugar ferramentas que costumam ficar espalhadas: cifras clássicas e codificações, cálculo de hashes, análise de força de senhas, calculadora de sub-redes, consulta de portas conhecidas, um glossário de ataques e defesas e um terminal simulado que chama todas essas ferramentas por comandos.

Tudo roda localmente no navegador. Não há login, nada é enviado a servidores e nada é salvo: ao recarregar a página, o site volta ao estado inicial. O projeto é apenas defensivo e educacional, ou seja, não faz varredura de rede, exploração de falhas nem qualquer tipo de ataque.

**Labs disponíveis:**

| Lab | O que faz |
| --- | --- |
| Crypto Lab | Caesar, ROT13, Vigenère, XOR, Base64, Hex e binário, com cifra e decifra em tempo real e força bruta de Caesar (25 chaves) |
| Hash Lab | MD5, SHA-1 e SHA-256, mais um visualizador do efeito avalanche (troque 1 letra e veja quantos bits do hash mudam) |
| Password Lab | Entropia, tempo estimado de quebra em 4 cenários, alerta de padrões fracos e gerador de senhas com aleatoriedade segura |
| Network Lab | Calculadora de sub-rede/CIDR com visão binária e tabela de portas conhecidas com o risco de cada uma |
| Wiki | Glossário com 17 verbetes (ataques, defesas e conceitos) e o OWASP Top 10 (2021) |
| Terminal | Terminal simulado com comandos como `help`, `hash`, `encode`, `decode`, `entropy`, `cidr`, `port` e `wiki` |

## Pré-requisitos e recursos utilizados

O grupo utilizou a linguagem **Dart** com o framework **Flutter** (versão web) e os seguintes pacotes externos:

1. [flutter_riverpod](https://pub.dev/packages/flutter_riverpod): gerenciamento de estado
2. [go_router](https://pub.dev/packages/go_router): navegação entre as telas
3. [google_fonts](https://pub.dev/packages/google_fonts): fonte monoespaçada JetBrains Mono
4. [crypto](https://pub.dev/packages/crypto): cálculo de MD5, SHA-1 e SHA-256
5. [flutter_lints](https://pub.dev/packages/flutter_lints): regras de análise de código (desenvolvimento)

Para rodar o projeto é necessário ter o [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e um navegador (por exemplo, o Google Chrome).

O projeto foi construído a partir da estrutura de um projeto-base em Flutter da disciplina (Ddm-2026-2), aproveitando a organização de pastas, o tema, as configurações e o roteamento. As partes de login, Firebase, salvamento de dados e o jogo original foram removidas.

## Passo a passo

1. Recebemos o projeto-base em Flutter e analisamos sua estrutura (rotas, tema, provedores de estado e configurações).
2. Removemos o login, o Firebase e todo o salvamento de dados (`shared_preferences`), deixando as preferências apenas em memória (`lib/providers/settings_provider.dart`).
3. Definimos o conceito do site: um kit de ferramentas de cibersegurança com visual de terminal, em vez de um jogo.
4. Criamos o tema escuro com verde fósforo, a fonte monoespaçada, o efeito de scanlines de CRT e a chuva de código da home (`lib/core/theme/`, `lib/widgets/crt_overlay.dart` e `lib/widgets/matrix_rain.dart`).
5. Implementamos a lógica pura de cada lab, separada da interface e testável (`lib/labs/`):
   - `cipher_algos.dart`: cifras e codificações
   - `hash_tools.dart`: hashes e diferença de bits
   - `password_tools.dart`: entropia, padrões fracos, tempo de quebra e gerador
   - `net_tools.dart`: cálculo CIDR e tabela de portas
   - `wiki_data.dart`: verbetes do glossário e OWASP Top 10
   - `terminal_engine.dart`: interpretador dos comandos do terminal
6. Criamos uma tela para cada lab (`lib/features/`), usando componentes compartilhados (`lib/widgets/lab_widgets.dart`).
7. Montamos a navegação com barra lateral no desktop e menu lateral no celular (`lib/widgets/app_shell.dart`), com as rotas em `lib/core/routing/`.
8. Adicionamos o idioma português/inglês, o tema claro/escuro, as cores de destaque e o tamanho de texto ajustável na tela de configurações.
9. Escrevemos testes para a lógica dos labs (`test/labs_test.dart`).
10. Publicamos o site na Vercel a partir do build web do Flutter.

## Instalação

Com o Flutter SDK instalado, execute os comandos abaixo no terminal:

```bash
git clone https://github.com/FelipeBonadia/nullcipher.git
cd nullcipher
flutter pub get
```

## Execução

Para rodar o site localmente no navegador:

```bash
flutter run -d chrome
```

Para rodar os testes:

```bash
flutter test
```

Para gerar a versão de produção (pasta `build/web`) e publicar na Vercel:

```bash
flutter build web --release
cd build/web
npx vercel --prod
```

**Comandos úteis no terminal do site:**

```
help
hash minha senha
encode caesar 3 hello world
decode caesar 3 khoor zruog
encode xor CHAVE segredo
entropy MinhaSenha123
cidr 192.168.10.37/24
port 22
wiki phishing
```

## Bugs/problemas conhecidos

- **Nada é salvo:** as configurações (tema, idioma, cor de destaque) voltam ao padrão ao recarregar a página. Isso é intencional, já que o projeto não usa login nem armazenamento.
- **Fonte depende da internet:** a fonte JetBrains Mono é carregada pelo `google_fonts` em tempo de execução. Sem conexão, o site usa uma fonte monoespaçada padrão do sistema.
- **Sem ícone do site:** a pasta `web/icons` está vazia, então o navegador pode exibir um aviso de favicon não encontrado no console. Isso não afeta o funcionamento.
- **Estimativas de senha são teóricas:** o tempo de quebra considera metade do espaço de busca e hashes rápidos. Contra algoritmos lentos como argon2 ou bcrypt, o tempo real é muito maior. A detecção de padrões fracos usa uma lista pequena de senhas comuns.
- **Cifras clássicas não são seguras:** Caesar, ROT13, Vigenère e XOR com chave curta existem aqui para fins didáticos e não devem proteger dados reais. MD5 e SHA-1 também têm colisões conhecidas.
- **Terminal simulado:** o terminal só chama as funções dos labs do próprio site e não executa comandos reais do sistema.

## Autores

* Felipe Bonadia ([FelipeBonadia](https://github.com/FelipeBonadia))

## Demais anotações e referências (opcional)

- [OWASP Top 10](https://owasp.org/www-project-top-ten/): lista de riscos mais críticos em aplicações web, usada na Wiki
- [Documentação do Flutter](https://docs.flutter.dev/): referência geral e guia de publicação web
- [Documentação do Riverpod](https://riverpod.dev/) e do [go_router](https://pub.dev/packages/go_router)
- Aviso ético: o conteúdo deste projeto é educacional. Testar ou invadir sistemas sem autorização é crime. Pratique apenas em sistemas seus ou com autorização por escrito.

## Imagens/screenshots

![Imagem 1](./foto1.png)

![Imagem 2](./foto2.png)

![Imagem 3](./foto3.png)
