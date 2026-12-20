<h1 align="center">🛰️ SpaceDesk Android AutoDock</h1>

<p align="center">
  O SpaceDesk Android AutoDock é um script para tablets Android antigos que transforma o tablet em um relógio de mesa que vira segundo monitor automaticamente.
  Quando o PC liga, o tablet abre o app configurado (Fully Kiosk ou spacedesk) e o traz para a frente. Quando o PC desliga, ele volta para o app de relógio.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Funcionando-brightgreen">
  <img src="https://img.shields.io/badge/Plataforma-Android-3DDC84?logo=android">
  <img src="https://img.shields.io/badge/Execução-Termux-red?logo=gnubash">
  <img src="https://img.shields.io/badge/Fonte-spacedesk-orange">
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
<li>Não usa a porta do spacedesk, então não dispara a janela "Connection Notification" no Windows</li>
<li>Tolera falhas isoladas antes de considerar o PC desligado</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 📱 CONTROLE DOS APPS

<ul>
<li>Abre o app escolhido (Fully Kiosk ou spacedesk) quando o PC liga</li>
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

O projeto tem dois scripts com papéis diferentes:

| Script | Onde fica | Papel |
|---|---|---|
| `monitor.sh` | Pasta **Download** do tablet | **Instalador.** Roda uma vez para gerar (ou atualizar) o monitor |
| `monitor_pc.sh` | Pasta home do Termux (`~/monitor_pc.sh`) | **Monitor.** Fica em loop verificando o PC e trocando de app |

O `monitor.sh` não é o monitor em si: ele contém um comando que grava o `~/monitor_pc.sh`. Por isso é preciso **executá-lo**. Apenas copiar o arquivo para o tablet não instala nada, e o Termux continuaria rodando a versão antiga do `~/monitor_pc.sh`.

---

## 🚀 Como utilizar

### 1. Instalar o Termux

O Termux da Play Store está desatualizado. Instale pelo **F-Droid**, no navegador do tablet:

<ol>
<li>Acesse <a href="https://f-droid.org/packages/com.termux/">f-droid.org/packages/com.termux</a> e toque em <code>Download APK</code>.</li>
<li>Instale o arquivo baixado (permita a instalação de fontes desconhecidas, se o Android pedir).</li>
<li>Repita o processo para o <a href="https://f-droid.org/packages/com.termux.boot/">Termux:Boot</a>.</li>
<li>Abra o <b>Termux:Boot</b> uma vez, senão ele não se registra para iniciar com o sistema.</li>
</ol>

> Instale o Termux e o Termux:Boot da **mesma fonte** (F-Droid). Misturar com Play Store ou GitHub causa conflito de assinatura.

### 2. Preparar o PC

<ol>
<li><b>Fixe o IP do PC</b> com uma reserva de DHCP no painel do roteador.</li>
<li><b>Descubra o IP</b> do PC: abra o Prompt de Comando e rode <code>ipconfig</code>.</li>
<li><b>Libere o ping</b> no Windows (PowerShell como administrador):</li>
</ol>

```
netsh advfirewall firewall add rule name="Permitir ping" protocol=icmpv4:8,any dir=in action=allow
```

> Se a conexão de rede do PC estiver como **Pública**, o Windows bloqueia o ping mesmo com a regra acima. Mude para **Privada** em Configurações de rede, ou pelo PowerShell: `Set-NetConnectionProfile -InterfaceAlias "Ethernet" -NetworkCategory Private`

Instale também o driver do [spacedesk](https://spacedesk.net/) no PC e o app no tablet.

### 3. Instalar o monitor no Termux

Envie o `monitor.sh` para a pasta **Download** do tablet (por AnyDesk, cabo ou nuvem). No Termux:

```bash
termux-setup-storage
bash ~/storage/downloads/monitor.sh
```

Toque em **Permitir** quando o Android pedir acesso ao armazenamento. O segundo comando executa o instalador, que gera o `~/monitor_pc.sh` e já o deixa executável.

Confira se o arquivo foi criado:

```bash
ls -l ~/monitor_pc.sh
```

> Não use `cp` para copiar o `monitor.sh` por cima do `~/monitor_pc.sh`. O arquivo é um instalador, com o `cat > ... << 'EOF'` dentro, e não funcionaria como monitor.

> Se aparecer o erro `bad interpreter` ou o instalador não terminar, o arquivo provavelmente tem fins de linha do Windows. Rode removendo o `\r`: `sed 's/\r$//' ~/storage/downloads/monitor.sh | bash`

### 4. Configurar o PC e os apps

As opções ficam no início do `monitor.sh`:

| Variável | Descrição |
|---|---|
| `PC_NOME` | Nome do PC na rede (ex.: `Phobos`). O Android costuma não resolver nomes do Windows, por isso existe o IP de reserva |
| `PC_IP_RESERVA` | IP fixo do PC, usado quando o nome não resolve (ex.: `192.168.100.71`). Pode ficar vazio |
| `PORTA_TESTE` | Porta do Windows usada como segundo teste quando o ping falha (padrão `135`). Não é a porta do spacedesk |
| `SPACEDESK` | Pacote do spacedesk (`ph.spacedesk.beta`) |
| `FULLY` | Pacote do Fully Kiosk (`de.ozerov.fully`) |
| `RELOGIO` | Pacote do app de relógio (`com.cama.app.huge80sclockPro`) |
| `APP_PC` | App que abre com o PC ligado: `"$SPACEDESK"` ou `"$FULLY"` |
| `INTERVALO` | Segundos entre as verificações (padrão `5`) |
| `FALHAS_PARA_DESLIGAR` | Falhas seguidas para considerar o PC desligado (padrão `3`) |

Edite o `monitor.sh` (por exemplo, trocando `APP_PC="$FULLY"` por `APP_PC="$SPACEDESK"`) e rode o instalador de novo para regravar o `~/monitor_pc.sh`.

Se preferir ajustar direto no monitor, use `nano ~/monitor_pc.sh`. Essas edições são perdidas na próxima vez que o instalador rodar.

Teste se o tablet enxerga o PC:

```bash
ping -c 1 192.168.100.71
```

### 5. Conferir os apps

Teste cada app à mão. O app deve abrir na frente:

```bash
LD_LIBRARY_PATH= /system/bin/am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -f 0x00020000 -p de.ozerov.fully
```

Troque `de.ozerov.fully` pelo pacote do spacedesk (`ph.spacedesk.beta`) ou do relógio (`com.cama.app.huge80sclockPro`) para testar os outros.

Para descobrir o pacote de outro app de relógio, liste os pacotes instalados e filtre pelo nome:

```bash
LD_LIBRARY_PATH= /system/bin/pm list packages | grep -i clock
```

### 6. Testar o script

Rode o monitor em primeiro plano:

```bash
~/monitor_pc.sh
```

<ul>
<li><b>Ligue o PC:</b> em poucos segundos o tablet abre o app definido em <code>APP_PC</code> na frente.</li>
<li><b>Desligue o PC:</b> em cerca de 15 segundos (3 falhas de 5 segundos) o relógio volta.</li>
</ul>

Para parar o teste: `Ctrl+C`.

O monitor não escreve nada no terminal. Para registrar cada troca de app, adicione esta linha no início da função `abrir_app()` do `monitor.sh` e rode o instalador de novo:

```bash
echo "$(date) abrindo $1" >> ~/monitor.log
```

Depois confira com `cat ~/monitor.log`.

### 7. Rodar em segundo plano

```bash
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
pgrep -af monitor_pc.sh
```

Se o `pgrep` mostrar uma linha, o monitor está rodando.

### 8. Ajustar as permissões do Android

Em **Configurações, Apps, Termux**:

<ul>
<li>ative <b>Exibir sobre outros apps</b> (sem isso o Android pode bloquear a abertura dos apps em segundo plano);</li>
<li>deixe a <b>Bateria sem restrições</b>.</li>
</ul>

Faça o mesmo para o **Termux:Boot**.

### 9. Iniciar junto com o tablet

```bash
mkdir -p ~/.termux/boot
cp boot/start.sh ~/.termux/boot/start.sh
chmod +x ~/.termux/boot/start.sh
```

O `boot/start.sh` precisa iniciar o `~/monitor_pc.sh`. Reinicie o tablet, espere 1 a 2 minutos e confira com:

```bash
pgrep -fa monitor_pc.sh
```

Se aparecer uma linha, o script subiu sozinho.

---

## 🔁 Atualizar o monitor

Depois de mudar qualquer opção no `monitor.sh` (IP, app, intervalo), regrave o monitor e reinicie o processo. O loop antigo continua com os valores antigos até ser encerrado:

```bash
bash ~/storage/downloads/monitor.sh
pkill -f monitor_pc.sh
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
```

---

## 📁 Arquivos

| Arquivo | Descrição |
|---|---|
| `monitor.sh` | Instalador: gera o `~/monitor_pc.sh` no Termux |
| `~/monitor_pc.sh` | Monitor gerado pelo instalador, fica em loop verificando o PC |
| `boot/start.sh` | Inicializador, copiado para `~/.termux/boot/start.sh` |

---

## 🛠️ Tecnologias

<ul>
<li>Shell Script (Bash)</li>
<li>Termux e Termux:Boot</li>
<li>Activity Manager do Android (<code>am</code>)</li>
<li>spacedesk e Fully Kiosk Browser</li>
<li>ICMP (ping) e teste de porta TCP</li>
</ul>

---

## 🎯 Casos de uso

<ul>
<li>Reaproveitar um tablet antigo como relógio de mesa</li>
<li>Ter um segundo monitor que só aparece quando o PC está ligado</li>
<li>Painéis de monitoramento ou dashboards ao lado do PC (com o Fully Kiosk)</li>
<li>Qualquer troca automática de app no Android conforme o estado de outro dispositivo na rede</li>
</ul>

---

## 🩺 Solução de problemas

**Abre o app errado (por exemplo, o spacedesk em vez do Fully).** Quase sempre é uma versão antiga do monitor rodando ou o instalador que não foi executado. Confira o arquivo e reinicie:

```bash
grep 'APP_PC=' ~/monitor_pc.sh
pkill -f monitor_pc.sh
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
```

O `grep` deve mostrar a definição `APP_PC="$FULLY"` (ou `"$SPACEDESK"`, conforme sua escolha). Se não mostrar nada, o `~/monitor_pc.sh` é de uma versão antiga: rode `bash ~/storage/downloads/monitor.sh` e reinicie.

**Continua abrindo o app errado.** Veja se o spacedesk ou o Fully têm opção de iniciar sozinhos (início automático ou reconexão ao detectar o servidor), e se existe outro script em `~/.termux/boot/` chamando uma cópia antiga do monitor.

**O monitor não detecta o PC.** Teste `ping -c 1 IP_DO_PC` no Termux. Se falhar, confira a regra de ping no firewall e se a rede do PC está como **Privada**.

---

## ⚠️ Observações

<ul>
<li>Testado em um tablet Android antigo, sem root. Outras versões podem exigir ajustes.</li>
<li>O PC precisa ter IP fixo e responder a ping ou ter a porta de teste acessível.</li>
<li>O monitor detecta o PC ligado, mas não garante que o servidor do spacedesk já esteja pronto. Se o app abrir antes da hora, ele tenta conectar de novo.</li>
<li>Se o PC apenas suspender e deixar de responder, o tablet volta para o relógio.</li>
<li>Os nomes de pacote podem mudar com atualizações dos apps.</li>
</ul>

---

## 🗑️ Parar e remover

```bash
pkill -f monitor_pc.sh
rm ~/.termux/boot/start.sh
rm ~/monitor_pc.sh
termux-wake-unlock
```

---

<p align="center">
  Desenvolvido para dar uma segunda vida a tablets antigos. 🛰️
</p>
