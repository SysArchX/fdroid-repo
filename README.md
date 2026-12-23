# SysArchX iOS Suite — Repositório F-Droid

Repositório privado de apps Android com visual do iOS 27 e Liquid Glass real.
Publicado no GitHub Pages. Esta página não mostra o IP da VPS.

## Como adicionar no seu Android

1. Abra o F-Droid.
2. Toque em **Configurações** > **Repositórios** > **+**.
3. Cole o endereço do repositório:

```
https://sysarchx.github.io/fdroid-repo/fdroid/repo
```

4. O F-Droid mostra a impressão digital da chave. Confira se é igual a esta:

```
69:60:98:01:E7:2A:A3:07:FA:E3:24:A3:60:C5:98:E7:54:F4:88:59:7E:5F:8B:FF:EF:74:9A:B2:F7:C6:AA:C1
```

5. Toque em **Adicionar**. Depois atualize a lista de apps.

Se você já tem uma versão do app instalada com outra assinatura, desinstale
antes. O Android recusa atualizar um app quando a chave de assinatura muda.

## Fingerprint SHA-256

O fingerprint acima é da chave que assina o índice do repositório
(`index-v1.jar` e `index-v2.json`). Formato aceito pelo F-Droid: 32 bytes
separados por dois pontos, sem espaços.

Sem os dois pontos:

```
69609801E72AA307FAE324A360C598E754F488597E5F8BFFEF749AB2F7C6AAC1
```

## Apps disponíveis

| App | Pacote | Versão | Categoria |
|---|---|---|---|
| Ajustes | `com.SysArchX.ajustes` | 1.0 (1) | System |

O ícone de cada app fica em `fdroid/repo/icons-*/`. O ícone do repositório
fica em `fdroid/repo/icons/icon.png`.

## Estrutura do repositório

```
.
├── .nojekyll            # impede o Jekyll de processar os arquivos
├── README.md
├── publicar_app.sh      # publica um APK novo e faz push
└── fdroid/
    ├── metadata/        # nome, resumo, descrição, ícones
    └── repo/            # APKs, índices assinados, ícones gerados
        ├── index-v1.jar
        ├── index-v2.json
        ├── entry.jar
        └── com.SysArchX.ajustes_1.apk
```

O endereço do repositório que você cola no F-Droid aponta para `fdroid/repo`.

## Publicar um app novo

Na VPS:

```bash
/home/lazaro/fdroid-suite/publicar_app.sh /caminho/para/app-debug.apk
```

O script copia o APK, roda `fdroid update --create-metadata --use-date-from-apk`,
faz commit e push. O F-Droid vê a versão nova em segundos, depois que você
atualiza o repositório dentro do app.

## Segurança

- A chave privada (`fdroid/keystore.p12`) e o `fdroid/config.yml` com a senha
  **não** estão neste repositório. Ficam só na VPS.
- O servidor não expõe endereço IP nem porta. Tudo é servido pelo GitHub Pages.

## Licença

Cada app tem sua própria licença. Veja o campo `License` nos metadados.
