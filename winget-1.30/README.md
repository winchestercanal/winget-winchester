# WinGet 1.30 – escolher o pacote por número

Deixa o WinGet atualizado e ativa a nova lista numerada, que aparece quando a busca encontra mais de um programa com o mesmo nome.

## 📺 Assista ao tutorial primeiro

No vídeo eu mostro cada passo na tela. Clique na imagem para assistir:

[![Tutorial WinGet 1.30 – Canal WINchester](https://img.youtube.com/vi/Y65SWC84HcA/hqdefault.jpg)](https://youtu.be/Y65SWC84HcA)

Depois é só seguir os passos abaixo junto com o vídeo.

---

## ✅ Passo a passo

**1. Abra o Terminal como administrador**

Clique com o **botão direito no menu Iniciar** e escolha **Terminal (Administrador)**.
No Windows 10, o nome é **Windows PowerShell (Admin)**.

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

## ❓ Dúvidas

**É seguro?**
O script só atualiza o WinGet e altera o arquivo de configuração dele, e faz um **backup** antes de mexer. O código está aberto: [winget-130.ps1](winget-130.ps1).

**Apareceu "abra o PowerShell como ADMINISTRADOR"**
Volte ao passo 1. O Terminal precisa ser aberto como **administrador**.

**Como desfazer?**
Cole este comando no Terminal (como administrador). Ele volta o WinGet para a versão normal:

```powershell
Repair-WinGetPackageManager -Latest -AllUsers -Force
```

---

<details>
<summary>🛠️ <b>Para quem prefere fazer na mão</b> (clique para abrir)</summary>

<br>

**1. Atualizar o WinGet** (Terminal como administrador):

```powershell
Install-Module Microsoft.WinGet.Client -Force
```
```powershell
Repair-WinGetPackageManager -Version 1.30.310 -IncludePreRelease -AllUsers -Force
```

**2. Abrir as configurações:**

```powershell
winget settings
```

**3.** Se o arquivo que abrir só tiver o `$schema` e linhas começando com `//`, **apague tudo** e cole o conteúdo de [settings.json](settings.json). Salve.

Se você já tinha outras configurações, acrescente apenas o bloco `experimentalFeatures`. Cuide das vírgulas: deve haver uma vírgula entre cada bloco e nenhuma depois do último.

**4. Conferir:**

```powershell
winget features
```

`interactivePackageSelection` deve aparecer como **Enabled**.

> A versão 1.30.310 ainda é pré-lançamento. Backups do settings ficam em
> `%LOCALAPPDATA%\Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\`

</details>
