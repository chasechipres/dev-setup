# A free cloud server that keeps Claude running

A Claude Code session that works on a schedule needs a computer that stays awake. This is how I run mine on an Oracle
Cloud **Always Free** server for $0, and how the same account hosts my website. I first wrote it for
[fine-print](https://github.com/chasechipres/fine-print), then moved it here because more than one project uses it.

**You need:** a Claude plan, a GitHub account, and a credit card for Oracle's identity check.

| | Cost |
|---|---|
| Oracle Cloud servers (Ampere A1, Always Free) | $0, with the quota policy below so nothing billable can be created |
| Tailscale (Personal plan, for the [browser desktop](#6-optional-the-desktop-in-any-browser)) | $0 |
| Cloudflare (DNS, proxy, SSL, for the [website](#7-optional-a-website-on-the-other-half)) | $0 |
| Claude plan, domain | what you already pay |

> The server holds live logins: Claude, GitHub and whatever your MCP servers connect to. Keep SSH key-only, never open
> the remote-desktop port to the internet, and give the desktop user a strong password.

[What I run](#what-i-run-on-mine) · [Let Claude do the clicking](#let-claude-do-the-clicking-optional)
· [1. Account](#1-oracle-account-and-a-0-guarantee) · [2. Server](#2-create-the-server) · [3. Set up](#3-set-up-the-server)
· [4. Start Claude](#4-start-claude) · [5. Day to day](#5-day-to-day) · [6. Browser desktop](#6-optional-the-desktop-in-any-browser)
· [7. Website](#7-optional-a-website-on-the-other-half) · [Troubleshooting](#troubleshooting)

## What I run on mine

| Server | Size | What it does |
|---|---|---|
| claude-box | 1 OCPU / 6 GB | Two Claude Code sessions in tmux: `fp` runs fine-print on a schedule, and `repos` does work on my other repos |
| web | 1 OCPU / 6 GB | [chasechipres.com](https://chasechipres.com), behind Cloudflare |

## Let Claude do the clicking (optional)

Oracle's console and Cloudflare's dashboard are mostly clicking, and Claude Code on your own computer can do it with the
`drive-screen` skill, which is in this repo's `forks` plugin with its [source and license](../UPSTREAMS.tsv). It
screenshots a window, clicks and types, and checks the screen after every action. Log in to Oracle and Cloudflare in
Chrome, then ask Claude to "use drive-screen to follow docs/oracle-cloud.md". What to expect:

- **You hand over the mouse and keyboard** while it runs. Touching them breaks the run.
- **You type every password and 2FA code yourself.** Claude stops at login pages.
- **It asks before anything outward-facing or destructive** (creating a server, saving a policy, deleting DNS records).
  Claude Code's auto mode also blocks some of these by itself, DNS changes for example. Switch it off with Shift+Tab and
  approve each step, or do that step by hand.
- **The terminal steps go over SSH instead,** which is faster and more reliable than driving a screen.

## 1. Oracle account and a $0 guarantee

1. **Sign up** at [oracle.com/cloud/free](https://www.oracle.com/cloud/free/). Pick a **home region** near you;
   it can't be changed, and Always Free servers only run there.
2. **Upgrade to Pay As You Go** (Billing → Upgrade and Manage Payment). Always Free resources stay free after
   the upgrade, and it gets you two things: A1 capacity is much easier to get, and Oracle doesn't reclaim idle
   servers (on free-only accounts, an instance that sits mostly idle for a week can be reclaimed).
3. **Add a quota policy** so nothing billable can be created, even by mistake. Identity & Security → Quota
   policies → Create, in the root compartment:

   ```
   zero compute-core quotas in tenancy
   zero compute-memory quotas in tenancy
   set compute-core quota standard-e2-micro-core-count to 2 in tenancy
   set compute-core quota standard-a1-core-count to 2 in tenancy
   set compute-memory quota standard-a1-memory-count to 12 in tenancy
   set compute-core quota standard-a1-core-regional-count to 2 in tenancy
   set compute-memory quota standard-a1-memory-regional-count to 12 in tenancy
   set block-storage quota total-storage-gb to 200 in tenancy
   set block-storage quota backup-count to 5 in tenancy
   set object-storage quota storage-bytes to 10000000000 in tenancy
   zero load-balancer quotas in tenancy
   set load-balancer quota lb-10mbps-micro-count to 1 in tenancy
   zero database quotas in tenancy
   zero filesystem quotas in tenancy
   zero vcn quota reserved-public-ip-count in tenancy
   ```

   The first two lines zero every compute shape; the rest allow back exactly the free amounts. Keep both A1
   pairs: the `-regional-count` lines are separate quotas, and without them creating an A1 server fails.
4. **Add a budget** (Billing → Budgets) of $1 with an alert at 1%. Budgets only email you; the quota policy
   is what actually blocks spending.

## 2. Create the server

Compute → Instances → Create instance:

| Setting | Value |
|---|---|
| Image | **Canonical Ubuntu 24.04** (the aarch64 build is picked to match the shape) |
| Shape | Ampere → **VM.Standard.A1.Flex**: **2 OCPU / 12 GB** for one server, or **1 OCPU / 6 GB** each for two ([what I do](#what-i-run-on-mine)). The free total is 2 OCPU / 12 GB. |
| Networking | create a new VCN and public subnet; **assign a public IPv4 address** |
| SSH keys | **Generate a key pair** and download both keys (or paste your own public key) |
| Boot volume | default (about 47 GB; 200 GB total is free) |

The smaller E2.1.Micro shape (1 GB of memory) is too small for a desktop and Chrome. If A1 says **out of
capacity**, try again later or another availability domain.

Move the private key somewhere safe (`~/.ssh/oracle.key`), make it readable only by you (`chmod 600` on
macOS/Linux; on Windows, `icacls` to remove other users), then connect:

```sh
ssh -i ~/.ssh/oracle.key ubuntu@<public IP>
```

If there's no public IP on the instance page: the instance → Attached VNICs → the VNIC → IPv4 addresses →
Edit → Ephemeral public IP.

## 3. Set up the server

Over SSH, update it, set its clock to your time zone (schedules use the server's clock), and install the tools, a
lightweight desktop and Chrome:

```sh
export DEBIAN_FRONTEND=noninteractive               # so the upgrade doesn't stop on a config-file prompt
sudo -E apt update && sudo -E apt -y full-upgrade
sudo timedatectl set-timezone America/Los_Angeles     # yours
sudo -E apt install -y git gh gitleaks tmux xfce4 xfce4-goodies xrdp   # apt's gitleaks is older; the hook handles it
curl -LsSf https://astral.sh/uv/install.sh | sh        # only for Python projects
curl -fsSL https://claude.ai/install.sh | bash
curl -fLo /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_arm64.deb
sudo -E apt install -y /tmp/chrome.deb
echo xfce4-session > ~/.xsession
sudo adduser xrdp ssl-cert && sudo systemctl enable --now xrdp
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target   # never suspend
sudo fallocate -l 4G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab   # swap, so a memory spike slows Chrome instead of killing it
sudo passwd ubuntu                                  # the remote-desktop login; make it strong
sudo reboot
```

`sudo passwd` asks for the password interactively, so run it in a real terminal, not through Claude Code's `!`
prefix (which has no terminal). The `~/.ssh/oracle.key` paths here are for macOS, Linux and bash; in Windows
PowerShell write `$HOME\.ssh\oracle.key`.

**Check that SSH still takes keys only.** `ubuntu` has a password now, and SSH is open to the internet. Both lines must say
`no`:

```sh
sudo sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication) '
```

If one says `yes`, run this and check again. The `10-` makes it win over the image's own files, since sshd keeps the first
value it reads:

```sh
printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' | sudo tee /etc/ssh/sshd_config.d/10-keys-only.conf
sudo systemctl reload ssh
```

**Where the tools come from:** two of those lines run an installer straight from its maker over HTTPS. To read one first, run it
with `| less` in place of `| sh` or `| bash`. Claude's installer checks what it downloads against a published checksum and
updates itself. Claude also has a [signed apt repository](https://code.claude.com/docs/en/setup), which you'd update by hand.
Chrome's package and Tailscale's script (step 6) each add their maker's signed one.

**Why a desktop:** Claude's `/login` and most MCP logins open a browser. A remote desktop gives the server a real
Chrome to finish those logins in, and it keeps running after you disconnect. Nothing else needs it.

**Connect to the desktop** through an SSH tunnel (port 3389 stays closed to the internet):

```sh
ssh -i ~/.ssh/oracle.key -L 13389:localhost:3389 ubuntu@<public IP>
```

Leave that open, then point a Remote Desktop client at `localhost:13389` (Windows: Remote Desktop Connection;
macOS: Microsoft's Windows App) and log in as `ubuntu` with the password you set.

**Set up Chrome** in the desktop (Applications → Internet → Google Chrome). On first launch it asks you to create
a **keyring** password, which encrypts its saved logins: reuse the desktop password, and expect to unlock it once
after each reboot (leaving it blank skips the prompt but stores your cookies unencrypted).

## 4. Start Claude

In a terminal **inside the remote desktop** (so browser logins land in that Chrome):

```sh
tmux new -s claude
gh auth login --web --git-protocol https && gh auth setup-git
git config --global user.name "Your Name" && git config --global user.email "you@example.com"
git clone https://github.com/chasechipres/dev-setup && ./dev-setup/install.sh    # my global rules
claude                                     # then: /login
```

- **Turn on Remote Control** for every session (`/config`), so you can send work to it from the Claude app.
- **Log in to MCP servers** with `/mcp`; each opens in the desktop's Chrome.
- **Put keys in a git-ignored `.env`** in the project that needs them, with your own editor, never in the chat.

A project that runs here adds its own steps. fine-print's are in its
[cloud notes](https://github.com/chasechipres/fine-print/blob/main/docs/cloud.md).

## 5. Day to day

When I use each way in, and when I restart what, is on [the workflow page](workflow.md#getting-into-the-server).

| To | Do |
|---|---|
| Check on it from anywhere (even a phone SSH app) | `ssh -i ~/.ssh/oracle.key ubuntu@<public IP>`, then `tmux attach -t claude`; detach with **Ctrl+B, D** (never type `exit` there) |
| Log in to something again | the remote desktop, through the tunnel (or in a browser with [step 6](#6-optional-the-desktop-in-any-browser)) |
| Leave the remote desktop | close its window; **don't log out**, which closes Chrome and any login waiting in it |
| After a reboot (yours or Oracle maintenance) | nothing, with [`sessions`](#keep-several-sessions-running); otherwise SSH in → `tmux new -s claude` → `claude --continue` in the project's folder |
| Update it, about once a month | `sudo apt update && sudo apt full-upgrade`, then reboot if `/var/run/reboot-required` exists |

Ubuntu installs its own security updates every day; `apt-config dump APT::Periodic::Unattended-Upgrade` should end in `"1"`.
The monthly update is for the rest: Chrome, Tailscale, and a new kernel, which needs the reboot.

### Keep several sessions running

Scheduled work lives inside a Claude session, so it stops when the server restarts. [`server/sessions`](../server/sessions) starts
every session listed in `~/.config/sessions.conf`, after a reboot or when you ask:

```sh
sudo loginctl enable-linger "$USER"       # your programs keep running when you log out
mkdir -p ~/.local/bin ~/.config
ln -s ~/dev-setup/server/sessions ~/.local/bin/
cp ~/dev-setup/server/sessions.conf ~/.config/    # mine: change it to your folders first
(crontab -l 2>/dev/null; echo '@reboot sleep 30; $HOME/.local/bin/sessions up') | crontab -
```

| Type | To |
|---|---|
| `sessions` | list them, with the memory each one uses |
| `sessions start NAME`, or `stop`, `restart` | do that to one |
| `sessions add whiteboard` | clone that repo of mine to `~/duet`, and start new sessions in it from the Claude app |
| `sessions add notes ~/notes` | keep a chat in that folder; add a model at the end for one other than Opus 5.6 |
| `sessions edit` | change a folder or model, then `sessions restart NAME` |

- **A chat** goes on with the last conversation in its folder, with the one-off tasks still to come and the repeating ones it had.
  Tasks missed while the server was off aren't made up, and a repeating task ends 30 days after it was made.
- **A chat for the home folder,** like `repos`, runs in a folder of its own, `~/sessions/repos`. Claude
  [never saves a yes](https://code.claude.com/docs/en/security#additional-safeguards) to "Trust this folder?" for the home folder,
  so there it would wait for you after every restart. It still pulls every repo in the home folder, works on them, and keeps the
  notes Claude made there. The cost: Claude's auto mode checks each edit outside `~/sessions/repos` first, where it let one in the
  home folder through.
- **Every start pulls first.** A chat updates the repo in its folder, or the repos inside it, up to three folders down. It skips and
  names any with uncommitted work or work that isn't on GitHub, and leaves another session's folder alone. If a pull fails, it says
  so and Claude still starts.
- **Every start sets the name** you see in the Claude app: `fp` is "fine-print on oracle vm", `repos` is "claude-box on oracle vm",
  and a chat you add is its own name plus "on oracle vm". A name you give one in the app lasts until its next start. To change one
  for good, edit `title` in the script.
- **The bot** is fine-print. Each start updates Claude, pulls, and sends the prompt that does a run that's due and adds each missing
  one once, because its schedule starts empty. Only a person can stop it.
- **A phone session** is optional, and I keep none. `sessions add whiteboard` starts one: it waits for you to start work from the
  Claude app, two at a time, each in its own worktree, on the model you pick there.
- **Memory:** all but the bot share 3 GB, so they can't crowd it out. The limits are at the top of the script.

**To restart one from your PC,** without opening the desktop:

```sh
ssh -t -i ~/.ssh/oracle.key ubuntu@<public IP> "~/.local/bin/sessions restart repos"
ssh -t -i ~/.ssh/oracle.key ubuntu@<public IP> "~/.local/bin/sessions restart fp"      # asks first; answer y, but not during a run
```

With Tailscale from [step 6](#6-optional-the-desktop-in-any-browser), use `claude-box` in place of the public IP. To look inside
afterwards, put `"tmux attach -t repos"` at the end instead.

Claude asks before it trusts a new folder, so open each session once (`tmux attach -t repos`) and answer. If a login expired, or
Claude asks whether to resume a long conversation after a long break, it waits there for you too. `sessions` doesn't add a repo named in `~/.claude/rules/off-limits.md`, and refuses a second session in
one folder.

**To move a chat that used to run in the home folder,** with its conversation: in its window, type `/cd ~/sessions/repos` (make the
folder first), choose **Yes, move here**, then restart it. Without the `/cd` it starts a new conversation, and the old one stays
under the home folder.

**To undo it:** `crontab -l | grep -v 'sessions up' | crontab -`, stop the sessions, and remove the two files.

## 6. Optional: the desktop in any browser

The SSH tunnel needs an SSH client and a Remote Desktop app on every device, which is awkward on a phone.
[Apache Guacamole](https://guacamole.apache.org/) puts the same desktop in a browser tab, and
[Tailscale](https://tailscale.com/) (a private network between your own devices, free for personal use) makes it
reachable over HTTPS from your devices only. No port opens to the internet: the Oracle firewall still allows only SSH.

1. **Install Docker and Tailscale** over SSH:

   ```sh
   sudo apt install -y docker.io docker-compose-v2 && sudo usermod -aG docker ubuntu
   curl -fsSL https://tailscale.com/install.sh | sh
   sudo tailscale up --hostname=claude-box    # prints a login link: open it and approve the server
   ```

   Log out of SSH and back in so the `docker` group applies.
2. **In the [Tailscale admin console](https://login.tailscale.com/admin):** DNS → turn on **MagicDNS** and
   **HTTPS Certificates**; Machines → claude-box → ⋯ → **Disable key expiry** (otherwise the server drops off
   your network after 180 days).
3. **Run Guacamole** from `~/guacamole/docker-compose.yml`. Use 1.6.0 or later: the 1.5.x images have no ARM
   build for the A1 server.

   ```yaml
   services:
     guacd:
       image: guacamole/guacd:1.6.0
       network_mode: host               # reaches xrdp on 127.0.0.1:3389; nothing is published
       command: ["-b", "127.0.0.1"]     # passed on to guacd: listen on localhost only
       restart: unless-stopped
     guacamole:
       image: guacamole/guacamole:1.6.0
       network_mode: host
       depends_on: [guacd]
       environment:
         GUACAMOLE_HOME: /etc/guacamole-home
         CATALINA_OPTS: -Xmx256m          # keep Tomcat small: Chrome and Claude share this server
         WEBAPP_CONTEXT: ROOT             # serve at / instead of /guacamole/
       volumes:
         - ./home:/etc/guacamole-home:ro
       restart: unless-stopped
   ```

   `~/guacamole/home/guacamole.properties` holds two lines, `guacd-hostname: 127.0.0.1` and `guacd-port: 4822`.
4. **Set the web login** with `~/guacamole/set-password.sh` (`chmod +x` it, then run it yourself in a terminal).
   It stores only a SHA-256 hash of the password, and the desktop connection stores no password: xrdp asks for
   the `ubuntu` one. That hash is quick to guess against if the file ever leaks, and Guacamole's file takes nothing
   stronger, so let a password manager make this password and use it nowhere else.

   ```sh
   #!/bin/sh
   set -e
   cd "$(dirname "$0")"
   printf "Guacamole username: "; read -r user
   stty -echo; printf "Guacamole password (16+ chars): "; read -r pw; printf "\nAgain: "; read -r pw2; stty echo; echo
   [ "$pw" = "$pw2" ] || { echo "passwords differ"; exit 1; }
   [ ${#pw} -ge 16 ] || { echo "use at least 16 characters"; exit 1; }
   hash=$(printf %s "$pw" | sha256sum | cut -d' ' -f1)
   umask 077
   cat > home/user-mapping.xml <<XML
   <user-mapping>
     <authorize username="$user" password="$hash" encoding="sha256">
       <connection name="claude-box desktop">
         <protocol>rdp</protocol>
         <param name="hostname">127.0.0.1</param>
         <param name="port">3389</param>
         <param name="username">ubuntu</param>
         <param name="security">any</param>
         <param name="ignore-cert">true</param>
         <param name="color-depth">24</param>
         <param name="resize-method">display-update</param>
         <param name="enable-wallpaper">false</param>
       </connection>
     </authorize>
   </user-mapping>
   XML
   chmod 644 home/user-mapping.xml   # the container must read it; it holds only a hash
   docker compose restart guacamole >/dev/null 2>&1 || true
   ```

   **`color-depth` must match the desktop session that's already running** (24 here). xrdp keeps one session
   per user and color depth, so a match rejoins the desktop where Chrome runs; a mismatch starts a second,
   empty one.
5. **Start it and publish it on your tailnet:**

   ```sh
   cd ~/guacamole && docker compose up -d
   sudo tailscale serve --bg --https=443 http://127.0.0.1:8080
   ```

   Both containers restart on their own after a reboot and use about 0.3 GB of memory. `tailscale serve status`
   shows the address, `https://claude-box.<your-tailnet>.ts.net/`.

   **Check that it's private.** Guacamole and xrdp listen on every interface, and two firewalls keep them in: Oracle's
   security list and Ubuntu's own rules, which allow only SSH. From a computer that isn't on your tailnet, both of these
   must time out or be refused:

   ```sh
   curl -m 5 http://<public IP>:8080
   curl -m 5 telnet://<public IP>:3389
   ```
6. **On each device** (Windows, Mac, phone), install Tailscale and sign in with the same account, open that
   address, log in, click **claude-box desktop**, and log in to xrdp as `ubuntu`.

- **Leave by closing the tab, never by logging out** of the desktop (logging out closes Chrome).
- **One viewer at a time:** opening it in Guacamole takes the desktop over from a connected Remote Desktop app,
  and the other way round. It's the same session either way.
- **Ctrl+Alt+Shift** opens Guacamole's menu: a clipboard box for copying text between your device and the
  desktop, an on-screen keyboard and display settings.
- Once Tailscale is up, SSH works over it too: `ssh -i ~/.ssh/oracle.key ubuntu@claude-box`.

## 7. Optional: a website on the other half

Oracle's free A1 allowance is 2 OCPU / 12 GB, so a 1 OCPU / 6 GB server for Claude leaves room for a second one. Mine
hosts [my website](https://chasechipres.com). You need a domain whose nameservers point at Cloudflare (add the site
in Cloudflare and change the nameservers at your registrar) and a static page.

1. **Second server:** same settings as above, same VCN and subnet, 1 OCPU / 6 GB. Your existing key works for
   both.
2. **Open 80 and 443** in Oracle: Networking → your VCN → Security Lists → Default → Add ingress rule, source
   `0.0.0.0/0`, TCP, ports `80,443`. Ubuntu's own firewall on Oracle also blocks them, so on the server:

   ```sh
   sudo apt install -y nginx certbot python3-certbot-nginx iptables-persistent
   n=$(sudo iptables -L INPUT -n --line-numbers | awk '$2 == "REJECT" { print $1; exit }')   # the rule that blocks the rest
   sudo iptables -I INPUT "${n:-1}" -m state --state NEW -p tcp -m multiport --dports 80,443 -j ACCEPT
   sudo iptables -L INPUT -n --line-numbers      # the new line must be above REJECT
   sudo netfilter-persistent save
   ```

3. **Deploy:** copy your page to `/var/www/html/`, set `server_name example.com www.example.com;` in
   `/etc/nginx/sites-enabled/default`, then `sudo nginx -t && sudo systemctl reload nginx`.
4. **DNS in Cloudflare:** delete any old A, AAAA or CNAME records for `@` and `www` (a previous host's), then add
   `A @ → <server IP>` and `A www → <server IP>`, both **DNS only** (grey cloud) for now.
5. **HTTPS:** once `nslookup example.com 1.1.1.1` shows the server's IP, run
   `sudo certbot --nginx -d example.com -d www.example.com --redirect`. Certbot renews it automatically.
6. **Turn on Cloudflare:** SSL/TLS → Configure → **Full (strict)** and save, *then* switch both records to
   **Proxied** (orange cloud). In that order: proxying first, with the default mode, can cause a redirect loop.

## Troubleshooting

| Symptom | Fix |
|---|---|
| A1 creation fails with a quota or limit error | the `standard-a1-*-regional-count` lines are missing from the quota policy |
| A1 says out of capacity | retry later or in another availability domain; Pay As You Go accounts get capacity more easily |
| Remote desktop shows a black screen | `~/.xsession` must contain `xfce4-session`; log out of other desktop sessions for that user |
| Guacamole opens a second, empty desktop | its `color-depth` doesn't match the running session's; find that in `/var/log/xrdp.log` and set it in `set-password.sh`, then rerun it |
| The Guacamole address doesn't load | Tailscale must be connected on that device, with MagicDNS and HTTPS Certificates on in the admin console |
| The website times out but `curl localhost` works on the server | check both the Oracle security list and the `iptables` rules |
| Cloudflare shows "too many redirects" | SSL/TLS mode isn't Full (strict) |
| Scheduled work runs at the wrong times | `timedatectl` shows the server's time zone; set it to yours |
