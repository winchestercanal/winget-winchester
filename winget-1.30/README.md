# WinGet 1.30 – escolher o pacote por número

Deixa o WinGet atualizado e ativa a nova lista numerada, que aparece quando a busca encontra mais de um programa com o mesmo nome.

## 📺 Assista ao tutorial primeiro

No vídeo eu mostro cada passo na tela. Clique na imagem para assistir:

[![Tutorial WinGet 1.30 – Canal WINchester](https://img.youtube.com/vi/Y65SWC84HcA/hqdefault.jpg)](https://youtu.be/Y65SWC84HcA)

Depois é só seguir os passos abaixo junto com o vídeo.

---

## ⚡ Opção 1: comando automático (mais simples e rápida)

É só copiar e colar um comando. O script faz tudo sozinho em menos de um minuto.

**1. Abra o Terminal como administrador**

Clique com o **botão direito no menu Iniciar** e escolha **Terminal (Administrador)**.
No Windows 10, o nome é **Windows PowerShell (Admin)**.
Se aparecer uma janela perguntando se quer permitir alterações, clique em **Sim**.

**2. Copie o comando abaixo**

Passe o mouse sobre a caixa cinza e clique no botão de copiar 📋 que aparece no canto direito.

```powershell
irm https://raw.githubusercontent.com/winchestercanal/winget-winchester/main/winget-1.30/winget-130.ps1 | iex
```

**3. Cole no Terminal e aperte Enter**

Para colar, use **Ctrl + V** ou clique com o botão direito dentro do Terminal.

**4. Responda às perguntas**

Digite **S** para sim ou **N** para não e aperte **Enter**.

**Pronto! 🎉** Feche o Terminal e abra de novo para usar.

---

## 🛠️ Opção 2: passo a passo manual (se o script não funcionar)

Se o comando da Opção 1 deu erro, faça na mão seguindo os passos abaixo, um de cada vez.

### Passo 1: abra o Terminal como administrador

Igual à Opção 1: **botão direito no menu Iniciar** e depois **Terminal (Administrador)**. No Windows 10, **Windows PowerShell (Admin)**.

### Passo 2: instale a ferramenta de atualização

Copie, cole no Terminal e aperte **Enter**:

```powershell
Install-Module Microsoft.WinGet.Client -Force
```

Se aparecer uma pergunta sobre instalar o **NuGet** ou sobre um **repositório não confiável**, digite a letra da opção **Sim** (S ou Y) e aperte **Enter**.

### Passo 3: atualize o WinGet para a versão 1.30

Copie, cole e aperte **Enter**. Pode demorar um pouco, então espere terminar:

```powershell
Repair-WinGetPackageManager -Version 1.30.310 -IncludePreRelease -AllUsers -Force
```

### Passo 4: confira a versão

**Feche o Terminal e abra de novo** (como administrador). Depois cole:

```powershell
winget --version
```

Tem que aparecer **v1.30.310**. Se aparecer um número menor, repita o Passo 3.

### Passo 5: abra o arquivo de configurações

Cole e aperte **Enter**:

```powershell
winget settings
```

O arquivo `settings.json` vai abrir. Se o Windows perguntar com qual programa abrir, escolha **Bloco de Notas**.

### Passo 6: substitua o conteúdo do arquivo

1. Clique dentro do arquivo e aperte **Ctrl + A** para selecionar tudo.
2. Aperte **Delete** para apagar.
3. Copie o código abaixo (botão 📋) e cole no arquivo com **Ctrl + V**:

```json
{
    "$schema": "https://aka.ms/winget-settings.schema.json",

    "experimentalFeatures": {
        "interactivePackageSelection": true
    },
    "output": {
        "locale": "pt-BR"
    }
}
```

4. Aperte **Ctrl + S** para salvar e feche o arquivo.

> ⚠️ **Já tinha mexido nesse arquivo antes?** Se havia outras configurações suas, não apague tudo. Acrescente só o bloco `"experimentalFeatures"` dentro das chaves `{ }` principais, com uma vírgula separando um bloco do outro e nenhuma vírgula depois do último.
>
> 💡 A parte `"output"` deixa as mensagens do WinGet em português. Se preferir em inglês, pode tirar esse bloco (e a vírgula antes dele).

### Passo 7: confira se ativou

Cole e aperte **Enter**:

```powershell
winget features
```

Na lista, **interactivePackageSelection** tem que aparecer como **Enabled**. **Pronto! 🎉**

---

## ❓ Dúvidas

**É seguro?**
O script só atualiza o WinGet e altera o arquivo de configuração dele, e faz um **backup** antes de mexer. O código está aberto: [winget-130.ps1](winget-130.ps1).

**Apareceu "abra o PowerShell como ADMINISTRADOR"**
Volte ao passo 1. O Terminal precisa ser aberto como **administrador**.

**Apareceu erro ao abrir o WinGet depois de editar o arquivo**
Provavelmente sobrou ou faltou uma vírgula. Repita o Passo 6 apagando tudo e colando o código de novo.

**Como desfazer?**
Cole este comando no Terminal (como administrador). Ele volta o WinGet para a versão normal:

```powershell
Repair-WinGetPackageManager -Latest -AllUsers -Force
```

O script da Opção 1 também guarda uma cópia da configuração antiga na pasta
`%LOCALAPPDATA%\Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\`
(arquivo `settings.json.backup-...`).
