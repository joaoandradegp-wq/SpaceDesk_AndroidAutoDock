<h1 align="center">🛰️ SpaceDesk Android AutoDock</h1>

<p align="center">
  O SpaceDesk Android AutoDock é um script para tablets Android antigos que transforma o tablet em um relógio de mesa que vira segundo monitor automaticamente.
  Quando o PC liga, o tablet abre o app configurado (Fully Kiosk ou SpaceDesk) e o traz para a frente. Quando o PC desliga, ele volta para o app de relógio.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Funcionando-brightgreen">
  <img src="https://img.shields.io/badge/Plataforma-Android-3DDC84?logo=android">
  <img src="https://img.shields.io/badge/Execução-Termux-red?logo=gnubash">
  <img src="https://img.shields.io/badge/Idioma-PT--BR-purple">
  <img src="https://img.shields.io/badge/Root-Não%20necessário-blue">
</p>

---

## ✨ Funcionalidades

<table>

<tr>
<td width="50%" valign="top">

#### 🖥️ DETECÇÃO DO PC

<ul>
<li>Detecta quando o PC liga ou desliga pela rede</li>
<li>Testa por ping e, se o ping falhar, tenta a porta 135 do Windows</li>
<li>Tenta primeiro o nome do PC e depois um IP de reserva</li>
<li>Não usa a porta do SpaceDesk, então não dispara a janela "Connection Notification" no Windows</li>
<li>Tolera falhas isoladas antes de considerar o PC desligado</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 📱 CONTROLE DOS APPS

<ul>
<li>Abre o app escolhido (Fully Kiosk ou SpaceDesk) quando o PC liga</li>
<li>Volta para o app de relógio quando o PC desliga</li>
<li>Abre os apps pelo nome do pacote e traz para a frente se já estiverem abertos</li>
<li>Não precisa saber o nome da atividade do app</li>
<li>Não precisa de root</li>
</ul><br>

</td>
</tr>

<tr>
<td width="50%" valign="top">

#### ⚙️ CONFIGURAÇÃO

<ul>
<li>Todas as opções ficam nas primeiras linhas do script</li>
<li>Define o nome e o IP do PC, a porta de teste, os apps e o intervalo de verificação</li>
<li>Escolhe qual app abre com o PC ligado (variável <code>APP_PC</code>)</li>
<li>Ajusta quantas falhas seguidas indicam PC desligado</li>
<li>Funciona com qualquer app de relógio</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 🔄 INICIALIZAÇÃO AUTOMÁTICA

<ul>
<li>Sobe sozinho quando o tablet liga, via Termux:Boot</li>
<li>Mantém o tablet acordado com o wake lock do Termux</li>
<li>Roda em segundo plano, sem precisar abrir o Termux</li>
<li>Pode ser parado com um único comando</li>
</ul><br>

</td>
</tr>

</table>

---

## 🧩 Como funciona

```mermaid
flowchart LR
    A[Monitor<br/>a cada 5 s] --> B{PC responde?}
    B -- Sim --> C[Abre APP_PC<br/>SpaceDesk ou Fully]
    B -- 3 falhas seguidas --> D[Abre o app<br/>de relógio]
    C --> A
    D --> A
```

O projeto tem três scripts com papéis diferentes:

| Script | Onde fica | Papel |
|---|---|---|
| `install.sh` | Pasta **Download** do tablet | 📦 **Instalador.** Roda uma vez para gerar (ou atualizar) o monitor |
| `monitor_pc.sh` | Home do Termux (`~/monitor_pc.sh`) | 🔁 **Monitor.** Fica em loop verificando o PC e trocando de app |
| `boot/start.sh` | Copiado para `~/.termux/boot/` | 🚀 **Inicializador.** Sobe o monitor junto com o tablet |

---

## 🚀 Instalação

### 1️⃣ Instalar o Termux

Instale pelo **F-Droid** (a versão da Play Store está desatualizada):

1. Baixe e instale o APK do [Termux](https://f-droid.org/packages/com.termux/) e do [Termux:Boot](https://f-droid.org/packages/com.termux.boot/).
2. Abra o **Termux:Boot** uma vez, senão ele não se registra para iniciar com o sistema.

> [!WARNING]
> Instale os dois da **mesma fonte** (F-Droid). Misturar com Play Store ou GitHub causa conflito de assinatura.

### 2️⃣ Preparar o PC

1. **Fixe o IP** com uma reserva de DHCP no roteador e descubra-o com `ipconfig`.
2. **Libere o ping** (PowerShell como administrador):

```powershell
netsh advfirewall firewall add rule name="Permitir ping" protocol=icmpv4:8,any dir=in action=allow
```

3. Instale o driver do [SpaceDesk](https://SpaceDesk.net/) no PC e o app no tablet.

> [!NOTE]
> Se a rede do PC estiver como **Pública**, o Windows bloqueia o ping mesmo com a regra. Mude para **Privada** nas configurações de rede ou use:
> `Set-NetConnectionProfile -InterfaceAlias "Ethernet" -NetworkCategory Private`

### 3️⃣ Instalar o monitor

Envie o `install.sh` para a pasta **Download** do tablet e, no Termux:

```bash
termux-setup-storage
bash ~/storage/downloads/install.sh
ls -l ~/monitor_pc.sh   # confere se foi criado
```

Toque em **Permitir** quando o Android pedir acesso ao armazenamento.

<details>
<summary>Erro <code>bad interpreter</code> ou o instalador não termina?</summary>

<br>

Provavelmente o arquivo tem fins de linha do Windows. Rode removendo o `\r`:

```bash
sed 's/\r$//' ~/storage/downloads/install.sh | bash
```

</details>

### 4️⃣ Conferir os apps

Teste cada app à mão; ele deve abrir na frente:

```bash
LD_LIBRARY_PATH= /system/bin/am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -f 0x00020000 -p de.ozerov.fully
```

Troque o pacote para testar os outros. Para descobrir o pacote de outro relógio:

```bash
LD_LIBRARY_PATH= /system/bin/pm list packages | grep -i clock
```

### 5️⃣ Testar

```bash
~/monitor_pc.sh
```

| Ação | Resultado |
|---|---|
| 🟢 Ligar o PC | Em poucos segundos o app de `APP_PC` abre na frente |
| 🔴 Desligar o PC | Em cerca de 15 s (3 falhas de 5 s) o relógio volta |

Pare com `Ctrl+C`.

<details>
<summary>Quer registrar cada troca de app em um log?</summary>

<br>

O monitor não escreve nada no terminal. Adicione esta linha no início da função `abrir_app()` do `install.sh` e rode o instalador de novo:

```bash
echo "$(date) abrindo $1" >> ~/monitor.log
```

Depois confira com `cat ~/monitor.log`.

</details>

### 6️⃣ Rodar em segundo plano

```bash
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
pgrep -af monitor_pc.sh   # uma linha = rodando
```

### 7️⃣ Permissões do Android

Em **Configurações → Apps → Termux** (e também no **Termux:Boot**):

- ✅ Ative **Exibir sobre outros apps** (sem isso o Android pode bloquear a abertura dos apps em segundo plano)
- ✅ Deixe a **Bateria sem restrições**

### 8️⃣ Iniciar junto com o tablet

```bash
mkdir -p ~/.termux/boot
cp boot/start.sh ~/.termux/boot/start.sh
chmod +x ~/.termux/boot/start.sh
```

O `boot/start.sh` precisa iniciar o `~/monitor_pc.sh`. Reinicie o tablet, espere 1 a 2 minutos e confira com `pgrep -fa monitor_pc.sh`.

---

## ⚙️ Configuração

As opções ficam no início do `install.sh`:

| Variável | Descrição | Exemplo / padrão |
|---|---|---|
| `PC_NOME` | Nome do PC na rede. O Android costuma não resolver nomes do Windows, por isso existe o IP de reserva | `Phobos` |
| `PC_IP_RESERVA` | IP fixo do PC, usado quando o nome não resolve. Pode ficar vazio | `192.168.100.71` |
| `PORTA_TESTE` | Porta do Windows usada quando o ping falha (não é a do SpaceDesk) | `135` |
| `SpaceDesk` | Pacote do SpaceDesk | `ph.SpaceDesk.beta` |
| `FULLY` | Pacote do Fully Kiosk | `de.ozerov.fully` |
| `RELOGIO` | Pacote do app de relógio | `com.cama.app.huge80sclockPro` |
| `APP_PC` | App que abre com o PC ligado | `"$SpaceDesk"` ou `"$FULLY"` |
| `INTERVALO` | Segundos entre as verificações | `5` |
| `FALHAS_PARA_DESLIGAR` | Falhas seguidas para considerar o PC desligado | `3` |

Teste se o tablet enxerga o PC: `ping -c 1 192.168.100.71`

### 🔁 Aplicar mudanças

Depois de editar o `install.sh`, regrave o monitor e reinicie o processo (o loop antigo mantém os valores antigos até ser encerrado):

```bash
bash ~/storage/downloads/install.sh
pkill -f monitor_pc.sh
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
```

> [!TIP]
> Dá para ajustar direto com `nano ~/monitor_pc.sh`, mas essas edições são perdidas na próxima vez que o instalador rodar.

---

## 🛠️ Tecnologias

<ul>
<li>Shell Script (Bash)</li>
<li>Termux e Termux:Boot</li>
<li>Activity Manager do Android (<code>am</code>)</li>
<li>SpaceDesk e Fully Kiosk Browser</li>
<li>ICMP (ping) e teste de porta TCP</li>
</ul>

---

## ⚠️ Observações

- Testado em um tablet Android antigo, sem root. Outras versões podem exigir ajustes.
- O PC precisa de IP fixo e responder a ping ou ter a porta de teste acessível.
- O monitor detecta o PC ligado, mas não garante que o servidor do SpaceDesk já esteja pronto; se o app abrir antes da hora, ele tenta reconectar.
- Se o PC apenas suspender e parar de responder, o tablet volta para o relógio.
- Os nomes de pacote podem mudar com atualizações dos apps.

---

<div align="center">

Desenvolvido para dar uma segunda vida a tablets antigos. 🛰️

</div>
