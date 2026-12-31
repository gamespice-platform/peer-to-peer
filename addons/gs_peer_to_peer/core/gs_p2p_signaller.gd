class_name GSP2PSignaller
extends GSSimP2PSignaller

## How two peers exchange the handful of messages they need to find each other.
##
## [b]Peer-to-peer needs a server to start, and no amount of marketing removes that.[/b]
## Two machines behind two routers cannot find each other without something both can
## reach. What peer-to-peer removes is the server carrying the *game traffic*, which is
## the expensive part; signalling is a few kilobytes once per session.
##
## The interface is deliberately tiny -- four verbs -- because every deployment has a
## different answer for where the rendezvous lives: a backbone, a lobby service, a
## WebSocket the game already has, a QR code and a clipboard. Two ship here:
## [GSP2PSignallerLoopback] for a suite, and [GSP2PSignallerHttp] for anything with a
## URL.

## Something arrived for us. [code]{from, kind, payload}[/code].
signal received(message: Dictionary)

## The signaller's own connection went away. Not the game's.
signal disconnected(reason: String)

var _result: Script = GSResult


## Announces a session and returns its code.
func host(_code: String, _info: Dictionary) -> GSResult:
	return GSResult.fail(GSError.CODE_UNSUPPORTED, "this signaller cannot host")


## Asks to join a session by code.
func join(_code: String, _info: Dictionary) -> GSResult:
	return GSResult.fail(GSError.CODE_UNSUPPORTED, "this signaller cannot join")


func connected() -> bool:
	return false


func signaller_name() -> String:
	return "none"
