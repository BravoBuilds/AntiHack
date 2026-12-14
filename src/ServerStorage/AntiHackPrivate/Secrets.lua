-- Configure in Studio or a private deployment copy, never in the public repository.
-- A trusted HTTPS relay can accept a Discord embed payload. Set endpoint(s) locally.
return {
 Webhooks = {}, -- keys: Detection, Strike, Kick, TemporaryBan, PermanentBan, Unban, Moderator, Error, Lifecycle, Test
 RelaySecretName = "", -- optional Creator Hub secret for relay Authorization header
}

