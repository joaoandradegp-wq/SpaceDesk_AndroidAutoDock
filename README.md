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
<li>Testa o PC por ping, usando o nome ou o IP configurado</li>
<li>Não usa a porta do SpaceDesk, então não dispara a janela "Connection Notification" no Windows</li>
<li>Tolera falhas isoladas antes de considerar o PC desligado</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 📱 CONTROLE DOS APPS

<ul>
<li>Abre o app escolhido (Fully Kiosk ou SpaceDesk) quando o PC liga</li>
<li>Volta para o app de relógio quando o PC desliga</li>
<li>Abre os apps pela atividade (<code>pacote/atividade</code>) e traz para a frente se já estiverem abertos</li>
<li>Não precisa de root</li>
</ul><br>

</td>
</tr>

<tr>
<td width="50%" valign="top">

#### ⚙️ CONFIGURAÇÃO

<ul>
<li>Todas as opções ficam nas primeiras linhas do script</li>
<li>Define o nome ou IP do PC, as atividades dos apps e o intervalo de verificação</li>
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
    A[Script<br/>verifica a cada INTERVALO] --> B{PC responde<br/>ao ping?}
    B -- Sim --> C[Abre APP_PC<br/>SpaceDesk ou Fully]
    B -- FALHAS_PARA_DESLIGAR<br/>falhas seguidas --> D[Abre o app<br/>de relógio]
    C --> A
    D --> A
```

O projeto é um único script, o `monitor.sh`, que roda no Termux (`~/monitor.sh`), fica em loop verificando o PC e troca de app conforme o estado dele.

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

### 3️⃣ Colocar o script no Termux

Envie o `monitor.sh` para a pasta **Download** do tablet e, no Termux:

```bash
termux-setup-storage
cp ~/storage/downloads/monitor.sh ~/monitor.sh
chmod +x ~/monitor.sh
```

Toque em **Permitir** quando o Android pedir acesso ao armazenamento.

Depois abra o script e ajuste as duas opções principais:

```bash
nano ~/monitor.sh
```

- `PC_NOME`: o IP fixo do PC (o mesmo do `ipconfig`)
- `APP_PC`: o app que abre com o PC ligado, `"$SPACEDESK_ATIV"` ou `"$FULLY_ATIV"`

### 4️⃣ Permissões do Android

Em **Configurações → Apps → Termux** (e também no **Termux:Boot**):

- ✅ Ative **Exibir sobre outros apps** (sem isso o Android pode bloquear a abertura dos apps em segundo plano)
- ✅ Deixe a **Bateria sem restrições**

### 5️⃣ Rodar em segundo plano

```bash
nohup ~/monitor.sh > ~/monitor.log 2>&1 &
pgrep -af monitor.sh   # uma linha = rodando
```

Para ver o registro das trocas de app: `cat ~/monitor.log`.

Para parar o script (por exemplo, antes de editar o `monitor.sh` e iniciar de novo):

```bash
pkill -f monitor.sh
```

Com o script rodando, o comportamento esperado é:

| Ação | Resultado |
|---|---|
| 🟢 Ligar o PC | Em poucos segundos o app de `APP_PC` abre na frente |
| 🔴 Desligar o PC | Em cerca de 15 s (3 falhas de 5 s, nos valores padrão) o relógio volta |

### 6️⃣ Iniciar junto com o tablet

Crie o arquivo de inicialização do Termux:Boot:

```bash
mkdir -p ~/.termux/boot
cat > ~/.termux/boot/start.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
nohup ~/monitor.sh > ~/monitor.log 2>&1 &
EOF
chmod +x ~/.termux/boot/start.sh
```

Reinicie o tablet, espere 1 a 2 minutos e confira com `pgrep -fa monitor.sh`. Se aparecer uma linha, o script subiu sozinho.

---

## 📍 Pacotes e atividades

Caminho de cada app no formato `pacote/atividade`, definido no início do `monitor.sh`:

| App | Variável | Pacote / atividade |
|---|---|---|
| SpaceDesk | `SPACEDESK_ATIV` | `ph.spacedesk.beta/ph.spacedesk.httpwww.spacedesk.SAActivityConnect` |
| Fully Kiosk | `FULLY_ATIV` | `de.ozerov.fully/de.ozerov.fully.MainActivity` |
| Relógio | `RELOGIO_ATIV` | `com.cama.app.huge80sclockPro/com.cama.app.huge80sclockPro.MainActivity` |

---

## 🛠️ Tecnologias

<ul>
<li>Shell Script (Bash)</li>
<li>Termux e Termux:Boot</li>
<li>Activity Manager do Android (<code>am</code>)</li>
<li>SpaceDesk e Fully Kiosk Browser</li>
<li>ICMP (ping)</li>
</ul>

---

## ⚠️ Observações

- Testado em um tablet Android antigo, sem root. Outras versões podem exigir ajustes.
- O PC precisa ter IP fixo e responder a ping.
- O script detecta o PC ligado, mas não garante que o servidor do SpaceDesk já esteja pronto. Se o app abrir antes da hora, ele tenta conectar de novo.
- Se o PC apenas suspender e deixar de responder, o tablet volta para o relógio.
- Os nomes de pacote e de atividade podem mudar com atualizações dos apps.

---

<p align="center">
  Desenvolvido para dar uma segunda vida a tablets antigos. 🛰️
</p>
