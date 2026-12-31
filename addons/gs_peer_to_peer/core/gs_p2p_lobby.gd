class_name GSP2PLobby
extends GSSimP2PLobby

## Who is in the session, who is hosting, and who hosts next.
##
## [b]Peer-to-peer is a lobby problem before it is a transport problem.[/b] The transport
## half is a dozen calls into an engine module; everything that actually goes wrong — two
## people joining the same slot, a code that was already used, a host leaving and nobody
## agreeing who takes over, two peers that both think they are the host — is here, and none
## of it involves a socket.
##
## This class deliberately holds no connection at all. It is the state a
## [GSP2PSession] keeps and the suite drives it directly.

## Somebody arrived or left.
signal membership_changed(members: PackedStringArray)

## The host changed, and who it is now.
signal host_changed(from_id: StringName, to_id: StringName)

const CHANNEL := "p2p"

## An alphabet with no character that can be misread aloud.
##
## [b]This matters more than the code length.[/b] 0 and O, 1 and I and l, and to a lesser
## extent 5 and S, are the commonest support request any game with a join code has — a
## player reads their code out over voice chat and the other person types a different one.
## Removing them costs about a bit and a half per character.
const ALPHABET := "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"

var code: String = ""
var host_id: StringName = &""

## member id -> [code]{name, ready, joined_at, latency_ms, stable}[/code].
var members: Dictionary = {}

var max_peers: int = 8
var _result: Script = GSResult


## Builds a join code from a stream.
##
## Takes a roll source rather than calling [method @GlobalScope.randi] so a suite can
## produce a known code, and so a host that generates one from a session seed produces the
## same code if it has to be rebuilt.
static func make_code(length: int, roll: Callable) -> String:
	var out := ""
	for i in range(maxi(4, length)):
		var u: float = clampf(float(roll.call(i)), 0.0, 0.999999)
		out += ALPHABET[int(u * float(ALPHABET.length()))]
	return out


## Whether [param candidate] could be a code this lobby issued.
##
## Checked before anything is looked up, so a malformed code is a refusal rather than a
## lookup — and a lookup is the thing an attacker would use to find out which codes exist.
static func is_code_shaped(candidate: String, length: int) -> bool:
	if candidate.length() != length:
		return false
	for i in range(candidate.length()):
		if not ALPHABET.contains(candidate[i]):
			return false
	return true


func describe_lines() -> PackedStringArray:
	var out := PackedStringArray()
	out.append("lobby %s: %d of %d" % [code if code != "" else "<no code>", members.size(), max_peers])
	for raw in member_ids():
		var id := StringName(raw)
		var m: Dictionary = members[id]
		out.append("  %-20s %s%s%s %d ms" % [
			str(m.get("name", raw)),
			"HOST " if id == host_id else "     ",
			"ready " if bool(m.get("ready", false)) else "      ",
			"" if bool(m.get("stable", true)) else "unstable ",
			int(m.get("latency_ms", 0)),
		])
	return out
