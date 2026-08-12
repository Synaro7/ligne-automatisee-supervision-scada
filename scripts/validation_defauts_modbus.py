"""Validation des défauts temporisés de la ligne OpenPLC via Modbus TCP."""

from __future__ import annotations

import sys
import time

from pymodbus.client import ModbusTcpClient

HOST, PORT, DEVICE_ID = "127.0.0.1", 5020, 1

CMD_ARMER, CMD_DEMARRER, CMD_ARRET, CMD_ACQUITTER = 0, 1, 2, 3
AU_RELACHE, PROTECTEUR_OK = 8, 9
PIECE_AU_POSTE, TRAITEMENT_OK, EVACUATION_OK = 10, 11, 12

# %QW0..%QW63 occupent les holding registers 0..63 ; %MW0 commence à 64.
REG_ETAT, REG_CODE_DEFAUT, REG_PIECES, REG_CYCLES, REG_DEFAUTS = 64, 65, 66, 67, 68


def check(response, action: str) -> None:
    if response.isError():
        raise RuntimeError(f"Échec Modbus pendant {action}: {response}")


def write_coil(client: ModbusTcpClient, address: int, value: bool) -> None:
    check(client.write_coil(address, value, device_id=DEVICE_ID), f"coil {address}={value}")


def pulse(client: ModbusTcpClient, address: int) -> None:
    write_coil(client, address, True)
    time.sleep(0.15)
    write_coil(client, address, False)
    time.sleep(0.15)


def values(client: ModbusTcpClient) -> list[int]:
    response = client.read_holding_registers(REG_ETAT, count=5, device_id=DEVICE_ID)
    check(response, "lecture %MW0..%MW4")
    return response.registers


def assert_values(client: ModbusTcpClient, state: int, fault: int, label: str) -> None:
    current = values(client)
    print(
        f"{label}: état={current[0]}, code_défaut={current[1]}, "
        f"pièces={current[2]}, cycles={current[3]}, défauts={current[4]}"
    )
    if current[0] != state or current[1] != fault:
        raise AssertionError(
            f"{label}: attendu état={state}, défaut={fault}; "
            f"obtenu état={current[0]}, défaut={current[1]}"
        )


def clear_fault(client: ModbusTcpClient) -> None:
    write_coil(client, AU_RELACHE, True)
    write_coil(client, PROTECTEUR_OK, True)
    pulse(client, CMD_ARRET)
    pulse(client, CMD_ACQUITTER)
    time.sleep(0.20)
    assert_values(client, 0, 0, "Après acquittement")


def start_cycle(client: ModbusTcpClient) -> None:
    pulse(client, CMD_ARMER)
    assert_values(client, 10, 0, "Ligne armée")
    pulse(client, CMD_DEMARRER)
    assert_values(client, 20, 0, "Cycle démarré")


def main() -> int:
    client = ModbusTcpClient(HOST, port=PORT, timeout=3)
    if not client.connect():
        print(f"Connexion impossible à {HOST}:{PORT}", file=sys.stderr)
        return 1

    try:
        # PLC-05 — timeout alimentation : 5 s sans capteur poste.
        clear_fault(client)
        start_cycle(client)
        print("Attente timeout alimentation (5 s)…")
        time.sleep(5.30)
        assert_values(client, 90, 10, "PLC-05 validé")

        # PLC-06 — timeout traitement : 8 s sans retour traitement OK.
        clear_fault(client)
        start_cycle(client)
        write_coil(client, PIECE_AU_POSTE, True)
        time.sleep(0.20)
        write_coil(client, PIECE_AU_POSTE, False)
        assert_values(client, 30, 0, "Traitement lancé")
        print("Attente timeout traitement (8 s)…")
        time.sleep(8.30)
        assert_values(client, 90, 11, "PLC-06 validé")

        # PLC-07 — timeout évacuation : 5 s sans capteur évacuation OK.
        clear_fault(client)
        start_cycle(client)
        write_coil(client, PIECE_AU_POSTE, True)
        time.sleep(0.20)
        write_coil(client, PIECE_AU_POSTE, False)
        time.sleep(3.20)
        write_coil(client, TRAITEMENT_OK, True)
        time.sleep(0.20)
        write_coil(client, TRAITEMENT_OK, False)
        assert_values(client, 40, 0, "Évacuation lancée")
        print("Attente timeout évacuation (5 s)…")
        time.sleep(5.30)
        assert_values(client, 90, 12, "PLC-07 validé")

        clear_fault(client)
        print("SUCCÈS : les trois défauts temporisés sont validés via Modbus TCP.")
        return 0
    finally:
        for address in (CMD_ARMER, CMD_DEMARRER, CMD_ARRET, PIECE_AU_POSTE, TRAITEMENT_OK, EVACUATION_OK):
            try:
                write_coil(client, address, False)
            except Exception:
                pass
        client.close()


if __name__ == "__main__":
    raise SystemExit(main())
