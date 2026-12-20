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
    A[Script<br/>a cada 5 s] --> B{PC responde<br/>ao ping?}
    B -- Sim --> C[Abre APP_PC<br/>SpaceDesk ou Fully]
    B -- 3 falhas seguidas --> D[Abre o app<br/>de relógio]
    C --> A
    D --> A
```

O projeto é um único script, o `install.sh`, que roda no Termux (`~/install.sh`), fica em loop verificando o PC e troca de app conforme o estado dele.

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

Envie o `install.sh` para a pasta **Download** do tablet e, no Termux:

```bash
termux-setup-storage
cp ~/storage/downloads/install.sh ~/install.sh
chmod +x ~/install.sh
```

Toque em **Permitir** quando o Android pedir acesso ao armazenamento.

<details>
<summary>Erro <code>bad interpreter</code> ou o script não roda?</summary>

<br>

Provavelmente o arquivo tem fins de linha do Windows. Remova o `\r`:

```bash
sed -i 's/\r$//' ~/install.sh
```

</details>

### 4️⃣ Conferir os apps

Teste cada app à mão; ele deve abrir na frente:

```bash
LD_LIBRARY_PATH= /system/bin/am start --user 0 -n "de.ozerov.fully/de.ozerov.fully.MainActivity" -f 0x00020000
```

Troque o valor de `-n` pela atividade do SpaceDesk ou do relógio para testar os outros.

Para descobrir o pacote de outro app de relógio, liste os pacotes instalados e filtre pelo nome:

```bash
LD_LIBRARY_PATH= /system/bin/pm list packages | grep -i clock
```

E para descobrir a atividade principal desse pacote:

```bash
LD_LIBRARY_PATH= /system/bin/cmd package resolve-activity --brief NOME_DO_PACOTE
```

### 5️⃣ Testar

```bash
bash ~/install.sh
```

| Ação | Resultado |
|---|---|
| 🟢 Ligar o PC | Em poucos segundos o app de `APP_PC` abre na frente |
| 🔴 Desligar o PC | Em cerca de 15 s (3 falhas de 5 s) o relógio volta |

O script escreve no terminal o horário de cada troca de app. Pare o teste com `Ctrl+C`.

### 6️⃣ Rodar em segundo plano

```bash
nohup ~/install.sh > ~/install.log 2>&1 &
pgrep -af install.sh   # uma linha = rodando
```

Para ver o registro das trocas de app: `cat ~/install.log`.

### 7️⃣ Permissões do Android

Em **Configurações → Apps → Termux** (e também no **Termux:Boot**):

- ✅ Ative **Exibir sobre outros apps** (sem isso o Android pode bloquear a abertura dos apps em segundo plano)
- ✅ Deixe a **Bateria sem restrições**

### 8️⃣ Iniciar junto com o tablet

Crie o arquivo de inicialização do Termux:Boot:

```bash
mkdir -p ~/.termux/boot
cat > ~/.termux/boot/start.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
nohup ~/install.sh > ~/install.log 2>&1 &
EOF
chmod +x ~/.termux/boot/start.sh
```

Reinicie o tablet, espere 1 a 2 minutos e confira com `pgrep -fa install.sh`. Se aparecer uma linha, o script subiu sozinho.

---

## ⚙️ Configuração

As opções ficam no início do `install.sh`:

| Variável | Descrição | Exemplo / padrão |
|---|---|---|
| `PC_NOME` | Nome ou IP do PC na rede. Prefira o IP fixo, pois o Android costuma não resolver nomes do Windows | `192.168.0.10` |
| `SPACEDESK_ATIV` | Atividade do SpaceDesk (`pacote/atividade`) | `ph.spacedesk.beta/ph.spacedesk.httpwww.spacedesk.SAActivityConnect` |
| `FULLY_ATIV` | Atividade do Fully Kiosk | `de.ozerov.fully/de.ozerov.fully.MainActivity` |
| `RELOGIO_ATIV` | Atividade do app de relógio | `com.cama.app.huge80sclockPro/com.cama.app.huge80sclockPro.MainActivity` |
| `APP_PC` | App que abre com o PC ligado | `"$SPACEDESK_ATIV"` ou `"$FULLY_ATIV"` |
| `INTERVALO` | Segundos entre as verificações | `5` |
| `FALHAS_PARA_DESLIGAR` | Falhas seguidas para considerar o PC desligado | `3` |

Teste se o tablet enxerga o PC: `ping -c 1 192.168.0.10`

### 🔁 Aplicar mudanças

Depois de editar o script (`nano ~/install.sh`), reinicie o processo. O loop antigo mantém os valores antigos até ser encerrado:

```bash
pkill -f install.sh
nohup ~/install.sh > ~/install.log 2>&1 &
```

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
