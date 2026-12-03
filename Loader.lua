import discord
from discord import app_commands
import aiohttp
import os
import asyncio
import json
import sys
import traceback
import logging
from aiohttp import web

# ==========================================
# LOGGING
# ==========================================
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.StreamHandler(sys.stdout)],
    force=True,
)
log = logging.getLogger("eclipse")

# ==========================================
# CONFIGURAÇÕES E VARIÁVEIS
# ==========================================
WORKER_URL = "https://eclipse-proxy.andrepequeno31.workers.dev"
DISCORD_PROXY_URL = os.environ.get("DISCORD_PROXY_URL", WORKER_URL).strip().rstrip("/")
SECRET = os.environ.get("SECRET", "")

CARGO_MEMBRO = 1577024678877204611       # cargo que pode interagir com o painel de membro
ADMIN_ID = 1573348089110986752           # só tu podes usar o painel admin / publicar painéis

USE_PROXY = bool(DISCORD_PROXY_URL)
DISCORD_API_BASE = f"{DISCORD_PROXY_URL}/discord" if USE_PROXY else "https://discord.com"

# ==========================================
# SCRIPT QUE O BOT ENTREGA AOS MEMBROS
# (muda aqui os valores por defeito das opções do loader)
# ==========================================
LOADER_URL = "https://raw.githubusercontent.com/StarFutXZ/Loader-Main/refs/heads/main/Loader.lua"
DEFAULT_AUTO_EXECUTE = True       # getgenv().AutoExecute
DEFAULT_CLOSE_ON_EXECUTE = True   # getgenv().CloseOnExecute (fecha o loader ao executar um script)

def gerar_script(key: str) -> str:
    """Devolve o código Lua pronto a colar no executor, já com a key do membro."""
    key = key.strip().replace('"', "").replace("'", "")
    return (
        "```lua\n"
        f'getgenv().Key = "{key}"\n'
        f"getgenv().AutoExecute = {str(DEFAULT_AUTO_EXECUTE).lower()}\n"
        f"getgenv().CloseOnExecute = {str(DEFAULT_CLOSE_ON_EXECUTE).lower()}\n"
        f'loadstring(game:HttpGet("{LOADER_URL}", true))()\n'
        "```"
    )

# ==========================================
# INTENTS E CLIENT
# ==========================================
intents = discord.Intents.default()
intents.message_content = True
intents.members = True
intents.presences = True

if USE_PROXY:
    import discord.http
    discord.http.Route.BASE = f"{DISCORD_PROXY_URL}/discord/api/v10"

bot = discord.Client(intents=intents)
tree = app_commands.CommandTree(bot)

# ==========================================
# SESSÃO HTTP GLOBAL
# ==========================================
_http: aiohttp.ClientSession | None = None

async def get_http() -> aiohttp.ClientSession:
    global _http
    if _http is None or _http.closed:
        _http = aiohttp.ClientSession(
            headers={"User-Agent": "EclipseBot/4.0 (+discord)"},
            timeout=aiohttp.ClientTimeout(total=30),
        )
    return _http

# ==========================================
# VALIDAÇÃO DO TOKEN
# ==========================================
async def validar_token(token: str) -> tuple[bool, str]:
    if not token:
        return False, "DISCORD_TOKEN vazio"
    if token.startswith('"') or token.startswith("'"):
        return False, "Token começa com aspas — remove"
    if token.startswith("Bot ") or token.startswith("bot "):
        return False, "Token começa com 'Bot ' — remove"

    url = f"{DISCORD_API_BASE}/api/v10/users/@me"
    try:
        http = await get_http()
        async with http.get(url, headers={"Authorization": f"Bot {token}"}) as r:
            body = await r.text()
            if r.status == 200:
                d = json.loads(body)
                return True, f"Token OK → {d.get('username')} (id={d.get('id')})"
            if r.status == 401:
                return False, "Token INVÁLIDO (401)"
            if r.status == 403:
                return False, "403 — Privileged Intents desligados"
            if r.status == 429:
                return False, "429 Rate limited"
            if "<html" in body.lower() or "cloudflare" in body.lower():
                return False, f"IP bloqueado pela Cloudflare (HTTP {r.status})"
            return False, f"HTTP {r.status}: {body[:150]}"
    except asyncio.TimeoutError:
        return False, "Timeout"
    except Exception as e:
        return False, f"{type(e).__name__}: {e}"

# ==========================================
# HELPERS
# ==========================================
def is_admin(interaction: discord.Interaction) -> bool:
    return interaction.user.id == ADMIN_ID

def tem_cargo_membro(interaction: discord.Interaction) -> bool:
    if not isinstance(interaction.user, discord.Member):
        return False
    return CARGO_MEMBRO in {r.id for r in interaction.user.roles}

async def api_request(endpoint: str) -> dict:
    try:
        http = await get_http()
        async with http.get(f"{WORKER_URL}{endpoint}") as resp:
            text = await resp.text()
            if resp.status != 200:
                return {"error": f"HTTP {resp.status}"}
            try:
                return json.loads(text)
            except Exception:
                return {"error": "Não-JSON"}
    except Exception as e:
        return {"error": str(e)}

# ==========================================
# MODAIS E VIEWS
# ==========================================
class ModalGetScript(discord.ui.Modal, title="Obter Script"):
    key_input = discord.ui.TextInput(label="Cola aqui a tua Key", placeholder="Eclipse-XXXX-XXXX-XXXX")
    async def on_submit(self, interaction: discord.Interaction):
        await interaction.response.defer(ephemeral=True, thinking=True)
        await interaction.followup.send(gerar_script(self.key_input.value), ephemeral=True)

class ModalRedeem(discord.ui.Modal, title="Resgatar Key"):
    key_input = discord.ui.TextInput(label="Cola aqui a tua Key")
    async def on_submit(self, interaction: discord.Interaction):
        await interaction.response.defer(ephemeral=True, thinking=True)
        res = await api_request(f"/api/redeem?key={self.key_input.value}&user={interaction.user.id}")
        if res.get("success"):
            await interaction.followup.send("✅ Key vinculada com sucesso!", ephemeral=True)
        else:
            await interaction.followup.send(f"❌ {res.get('error', 'Erro')}", ephemeral=True)

class ModalDeleteKey(discord.ui.Modal, title="Eliminar Key"):
    key_input = discord.ui.TextInput(label="Cola aqui a Key")
    async def on_submit(self, interaction: discord.Interaction):
        await interaction.response.defer(ephemeral=True, thinking=True)
        res = await api_request(f"/api/delete?key={self.key_input.value}&secret={SECRET}&user={interaction.user.id}")
        if res.get("success"):
            await interaction.followup.send("✅ Key eliminada.", ephemeral=True)
        else:
            await interaction.followup.send(f"❌ {res.get('error', 'Erro')}", ephemeral=True)

class MenuKeysView(discord.ui.View):
    def __init__(self, keys, user_id):
        super().__init__(timeout=120)
        self.user_id = user_id
        options = [discord.SelectOption(label=k, value=k, emoji="🔑") for k in keys[:25]]
        sel = discord.ui.Select(placeholder="Seleciona...", options=options)
        sel.callback = self._cb
        self.add_item(sel)
    async def _cb(self, interaction: discord.Interaction):
        if interaction.user.id != self.user_id: return
        await interaction.response.send_message(f"`{interaction.data['values'][0]}`", ephemeral=True)

class PainelView(discord.ui.View):
    def __init__(self): super().__init__(timeout=None)

    @discord.ui.button(label="Get Script", style=discord.ButtonStyle.success, emoji="📜", custom_id="btn_get_script", row=0)
    async def b1(self, i, b):
        if not tem_cargo_membro(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.send_modal(ModalGetScript())

    @discord.ui.button(label="Redeem Key", style=discord.ButtonStyle.primary, emoji="🎟️", custom_id="btn_redeem_key", row=0)
    async def b2(self, i, b):
        if not tem_cargo_membro(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.send_modal(ModalRedeem())

    @discord.ui.button(label="Reset HWID", style=discord.ButtonStyle.danger, emoji="🔄", custom_id="btn_reset_hwid", row=0)
    async def b3(self, i, b):
        if not tem_cargo_membro(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.defer(ephemeral=True, thinking=True)
        res = await api_request(f"/api/mykeys?user={i.user.id}")
        keys = res.get("keys", [])
        if not keys:
            return await i.followup.send("❌ Sem keys.", ephemeral=True)
        view = discord.ui.View()
        for k in keys[:5]:
            view.add_item(ResetButton(k, i.user.id))
        await i.followup.send("🔽 Seleciona a key para resetar o HWID:", view=view, ephemeral=True)

    @discord.ui.button(label="Minhas Keys", style=discord.ButtonStyle.secondary, emoji="📋", custom_id="btn_minhas_keys", row=1)
    async def b4(self, i, b):
        if not tem_cargo_membro(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.defer(ephemeral=True, thinking=True)
        res = await api_request(f"/api/mykeys?user={i.user.id}")
        keys = res.get("keys", [])
        if not keys:
            return await i.followup.send("❌ Sem keys.", ephemeral=True)
        await i.followup.send("📋 Seleciona:", view=MenuKeysView(keys, i.user.id), ephemeral=True)

class AdminView(discord.ui.View):
    def __init__(self): super().__init__(timeout=None)

    @discord.ui.button(label="Gerar Key", style=discord.ButtonStyle.success, emoji="🔑", custom_id="btn_admin_gerar_key", row=0)
    async def b1(self, i, b):
        if not is_admin(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.defer(ephemeral=True, thinking=True)

        # Gera key sem dono (user só se associa via Redeem)
        res = await api_request(f"/api/create?secret={SECRET}")

        if res.get("success"):
            await i.followup.send(f"`{res.get('key')}`", ephemeral=True)
        else:
            await i.followup.send(f"❌ {res.get('error', 'Erro')}", ephemeral=True)

    @discord.ui.button(label="Eliminar Key", style=discord.ButtonStyle.danger, emoji="🗑️", custom_id="btn_admin_eliminar_key", row=0)
    async def b2(self, i, b):
        if not is_admin(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.send_modal(ModalDeleteKey())

    @discord.ui.button(label="Ver Keys", style=discord.ButtonStyle.secondary, emoji="👁️", custom_id="btn_admin_ver_keys", row=1)
    async def b3(self, i, b):
        if not is_admin(i):
            return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
        await i.response.defer(ephemeral=True, thinking=True)

        res = await api_request("/api/allkeys")

        if "error" in res:
            return await i.followup.send(f"❌ {res['error']}", ephemeral=True)

        keys = res.get("keys", [])
        if not keys:
            return await i.followup.send("❌ Nenhuma key.", ephemeral=True)

        linhas = []
        for k in keys:
            # Prepara para ler o novo formato (dicionário com user_id) ou o antigo (apenas string)
            if isinstance(k, dict):
                key_val = k.get("key", "Desconhecida")
                user_id = k.get("user_id")

                if user_id and str(user_id) != "None" and str(user_id) != "":
                    linhas.append(f"🔑 `{key_val}` | 👤 <@{user_id}>")
                else:
                    linhas.append(f"🔑 `{key_val}` | 👤 *Não vinculada*")
            else:
                # Fallback: caso o worker ainda envie apenas a string da key
                linhas.append(f"🔑 `{k}` | 👤 *Não vinculada*")

        msg = f"**📊 Keys ({len(keys)}):**\n\n" + "\n".join(linhas)

        if len(msg) > 2000:
            msg = msg[:1990] + "\n... (cortado)"

        await i.followup.send(msg, ephemeral=True)

class ResetButton(discord.ui.Button):
    def __init__(self, key, owner_id):
        super().__init__(label=key, style=discord.ButtonStyle.secondary)
        self.key = key
        self.owner_id = owner_id
    async def callback(self, i: discord.Interaction):
        if i.user.id != self.owner_id:
            return await i.response.send_message("❌ Este menu não é teu.", ephemeral=True)
        await i.response.defer(ephemeral=True, thinking=True)
        res = await api_request(f"/api/resethwid?key={self.key}&user={i.user.id}")
        if res.get("success"):
            await i.followup.send("✅ HWID resetado com sucesso! Já podes usar a key noutro dispositivo.", ephemeral=True)
        else:
            await i.followup.send(f"❌ {res.get('error')}", ephemeral=True)

# ==========================================
# COMANDOS
# ==========================================
@tree.command(name="member-panel", description="Painel Público")
async def member_panel(i: discord.Interaction):
    if not is_admin(i):
        return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
    payload = {"flags": 32768, "components": [{"type": 17, "components": [{"type": 10, "content": "🌙 **Eclipse Hub — Painel**"}, {"type": 14, "divider": True}, {"type": 1, "components": [{"type": 2, "style": 3, "label": "Get Script", "custom_id": "btn_get_script"}, {"type": 2, "style": 1, "label": "Redeem Key", "custom_id": "btn_redeem_key"}, {"type": 2, "style": 4, "label": "Reset HWID", "custom_id": "btn_reset_hwid"}]}, {"type": 1, "components": [{"type": 2, "style": 2, "label": "Minhas Keys", "custom_id": "btn_minhas_keys"}]}]}]}
    http = await get_http()
    async with http.post(f"{DISCORD_API_BASE}/api/v10/channels/{i.channel.id}/messages", json=payload, headers={"Authorization": f"Bot {os.environ.get('DISCORD_TOKEN')}", "Content-Type": "application/json"}) as r:
        if r.status not in (200, 201): return await i.response.send_message(f"❌ {r.status}", ephemeral=True)
    await i.response.send_message("✅ Enviado.", ephemeral=True)

@tree.command(name="admin-panel", description="Painel Admin")
async def admin_panel(i: discord.Interaction):
    if not is_admin(i):
        return await i.response.send_message("❌ Sem permissão.", ephemeral=True)
    payload = {"flags": 32768, "components": [{"type": 17, "components": [{"type": 10, "content": "🛠️ **Eclipse Hub — Admin**"}, {"type": 14, "divider": True}, {"type": 1, "components": [{"type": 2, "style": 3, "label": "Gerar Key", "custom_id": "btn_admin_gerar_key"}, {"type": 2, "style": 4, "label": "Eliminar Key", "custom_id": "btn_admin_eliminar_key"}]}, {"type": 1, "components": [{"type": 2, "style": 2, "label": "Ver Keys", "custom_id": "btn_admin_ver_keys"}]}]}]}
    http = await get_http()
    async with http.post(f"{DISCORD_API_BASE}/api/v10/channels/{i.channel.id}/messages", json=payload, headers={"Authorization": f"Bot {os.environ.get('DISCORD_TOKEN')}", "Content-Type": "application/json"}) as r:
        if r.status not in (200, 201): return await i.response.send_message(f"❌ {r.status}", ephemeral=True)
    await i.response.send_message("✅ Enviado.", ephemeral=True)

# ==========================================
# ON READY & MAIN
# ==========================================
@bot.event
async def on_ready():
    log.info(f"[BOT] ✅ Ligado como {bot.user} (id={bot.user.id})")
    bot.add_view(PainelView())
    bot.add_view(AdminView())
    try:
        await tree.sync()
        log.info("[BOT] ✅ Slash commands sincronizados")
    except Exception:
        log.exception("[BOT] sync falhou")

async def main():
    print("=" * 60, flush=True)
    print("[MAIN] A INICIAR", flush=True)
    print(f"[MAIN] Python {sys.version.split()[0]} | discord.py {discord.__version__}", flush=True)
    if USE_PROXY:
        print(f"[MAIN] ✅ Discord via proxy: {DISCORD_API_BASE}", flush=True)
    print("=" * 60, flush=True)

    token = os.environ.get("DISCORD_TOKEN", "").strip()

    app = web.Application()
    app.router.add_get("/", lambda r: web.Response(text="OK"))
    runner = web.AppRunner(app)
    await runner.setup()
    port = int(os.environ.get("PORT", 8080))
    site = web.TCPSite(runner, "0.0.0.0", port)
    await site.start()
    log.info(f"[MAIN] ✅ Porta {port} aberta")

    if not token:
        log.error("[MAIN] ❌ DISCORD_TOKEN em falta")
        while True: await asyncio.sleep(3600)

    while True:
        ok, msg = await validar_token(token)
        if ok:
            log.info(f"[MAIN] ✅ {msg}")
            break
        if "429" in msg or "bloqueado" in msg.lower():
            log.warning(f"[MAIN] ⚠️ {msg}. Retry em 60s...")
            await asyncio.sleep(60)
            continue
        log.error(f"[MAIN] ❌ {msg}")
        while True: await asyncio.sleep(3600)

    try:
        await bot.start(token)
    except Exception:
        log.exception("[BOT] ❌ Crash no bot.start()")
    finally:
        if _http and not _http.closed: await _http.close()
        await runner.cleanup()

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except Exception:
        log.exception("========== CRASH FATAL ==========")
        raise
