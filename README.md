# TerlineT

Aplicativo Flutter de teleprompter para criadores de conteúdo. Escreva um
roteiro, abra a câmera frontal e acompanhe o texto com rolagem ajustável.
Vídeos de instruções podem ser colocados em `assets/videos/`.

## Executar

```shell
flutter pub get
flutter run
```

O aplicativo pede permissão para usar a câmera. No navegador, a câmera requer
uma origem segura (HTTPS ou `localhost`) e autorização do usuário.

## Publicação web

Cada envio para `main` executa os testes, compila o Flutter Web com o caminho
do projeto e publica o site no GitHub Pages:

<https://terlinet.github.io/influencer/>
