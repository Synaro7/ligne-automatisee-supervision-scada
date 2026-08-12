"""Validation Modbus TCP du cycle nominal de la ligne OpenPLC.

Exécution depuis PowerShell :
    py -m pip install pymodbus==3.11.2
    py scripts\validation_cycle_modbus.py

Le script est un banc de test déterministe : il écrit les commandes et
capteurs virtuels du PLC via Modbus TCP, puis lit les registres d'état.
"""

from __future__ import annotations

import sys
import time

from pymodbus.client import ModbusTcpClient

HOST = "127.0.0.1"
PORT = 5020
DEVICE_ID = 1

# Coils Modbus (adressage à partir de zéro)
CMD_ARMER = 0          # %QX0.0
CMD_DEMARRER = 1       # %QX0.1
CMD_ARRET = 2          # %QX0.2
CMD_ACQUITTER = 3      # %QX0.3
AU_RELACHE = 8         # %QX1.0
PROTECTEUR_OK = 9      # %QX1.1
PIECE_AU_POSTE = 10    # %QX1.2
TRAITEMENT_OK = 11     # %QX1.3
EVACUATION_OK = 12     # %QX1.4

# Holding registers : %QW occupe 0..63 dans notre configuration,
# donc %MW0..%MW4 commencent à l'adresse 64.
REG_ETAT = 64
REG_CODE_DEFAUT = 65
REG_PIECES = 66
REG_CYCLES = 67
REG_DEFAUTS = 68


def check(response, action: str) -> None:
    if response.isError():
        raise RuntimeError(f"Échec Modbus pendant {action}: {response}")


def write_coil(client: ModbusTcpClient, address: int, value: bool) -> None:
    check(
        client.write_coil(address=address, value=value, device_id=DEVICE_ID),
        f"écriture coil {address}={value}",
    )


def pulse(client: ModbusTcpClient, address: int) -> None:
    write_coil(client, address, True)
    time.sleep(0.15)
    write_coil(client, address, False)
    time.sleep(0.15)


def registers(client: ModbusTcpClient) -> list[int]:
    response = client.read_holding_registers(
        address=REG_ETAT, count=5, device_id=DEVICE_ID
    )
    check(response, "lecture des registres %MW0 à %MW4")
    return response.registers


def assert_state(client: ModbusTcpClient, expected: int, label: str) -> None:
    values = registers(client)
    state = values[0]
    print(
        f"{label}: état={state}, code_défaut={values[1]}, "
        f"pièces={values[2]}, cycles={values[3]}, défauts={values[4]}"
    )
    if state != expected:
        raise AssertionError(f"{label}: état attendu {expected}, état lu {state}")


def main() -> int:
    client = ModbusTcpClient(HOST, port=PORT, timeout=3)
    if not client.connect():
        print(f"Connexion impossible à {HOST}:{PORT}", file=sys.stderr)
        return 1

    try:
        # Mise en condition saine puis acquittement du défaut initial attendu.
        write_coil(client, AU_RELACHE, True)
        write_coil(client, PROTECTEUR_OK, True)
        pulse(client, CMD_ACQUITTER)
        time.sleep(0.25)
        assert_state(client, 0, "Après acquittement")

        # Cycle nominal : armer -> alimenter -> traiter -> évacuer.
        pulse(client, CMD_ARMER)
        assert_state(client, 10, "Ligne armée")

        pulse(client, CMD_DEMARRER)
        assert_state(client, 20, "Alimentation")

        write_coil(client, PIECE_AU_POSTE, True)
        time.sleep(0.20)
        write_coil(client, PIECE_AU_POSTE, False)
        assert_state(client, 30, "Traitement")

        time.sleep(3.20)  # temporisation minimale de traitement
        write_coil(client, TRAITEMENT_OK, True)
        time.sleep(0.20)
        write_coil(client, TRAITEMENT_OK, False)
        assert_state(client, 40, "Évacuation")

        write_coil(client, EVACUATION_OK, True)
        time.sleep(0.20)
        write_coil(client, EVACUATION_OK, False)
        assert_state(client, 10, "Cycle terminé")

        print("SUCCÈS : cycle nominal validé via Modbus TCP.")
        return 0
    finally:
        # Laisse la ligne dans un état sûr et conserve les permissifs sains.
        write_coil(client, CMD_ARMER, False)
        write_coil(client, CMD_DEMARRER, False)
        write_coil(client, PIECE_AU_POSTE, False)
        write_coil(client, TRAITEMENT_OK, False)
        write_coil(client, EVACUATION_OK, False)
        client.close()


if __name__ == "__main__":
    raise SystemExit(main())
