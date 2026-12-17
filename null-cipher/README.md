# NULL//CIPHER

Kit de ferramentas de ciberseguranca que roda 100% no navegador (Flutter Web).
Educacional e defensivo: nada de scanner, exploit ou ataque.

- Sem login e sem armazenamento: tudo vive em memoria e volta ao padrao ao recarregar.
- Sem chamadas de rede: toda a logica roda localmente.

## Labs

| Lab | O que faz |
| --- | --- |
| Crypto | Caesar, ROT13, Vigenere, XOR, Base64, Hex e binario (cifra/decifra ao vivo + forca bruta de Caesar) |
| Hash | MD5, SHA-1, SHA-256 e visualizador do efeito avalanche |
| Password | Entropia, tempo estimado de quebra, padroes fracos e gerador seguro |
| Network | Calculadora de sub-rede/CIDR e tabela de portas conhecidas com risco |
| Wiki | Glossario de ataques/defesas/conceitos e OWASP Top 10 (2021) |
| Terminal | Terminal simulado que chama os labs (`help`, `hash`, `encode`, `entropy`, `cidr`, `port`, `wiki`...) |

## Rodar

```bash
cd null-cipher
flutter pub get
flutter run -d chrome
```

## Testes

```bash
flutter test
```

## Estrutura

- `lib/labs/`: logica pura (cifras, hash, senha, rede, wiki, motor do terminal)
- `lib/features/`: uma pasta por tela
- `lib/widgets/`: shell de navegacao, efeito CRT, chuva de codigo, componentes
- `lib/providers/settings_provider.dart`: preferencias em memoria (Riverpod)
