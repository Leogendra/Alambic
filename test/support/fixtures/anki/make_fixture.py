"""Makes the Anki package the tests read, with the official Anki library.

    python -m venv venv && venv/bin/pip install anki==26.11
    venv/bin/python make_fixture.py

Writes `decks.apkg` next to this script, in the layout that Anki exports by
default.
"""

import os
import struct
import tempfile
import zlib

from anki.collection import Collection, ExportAnkiPackageOptions

HERE = os.path.dirname(os.path.abspath(__file__))


def png(width: int, height: int) -> bytes:
    """A red image."""

    def chunk(kind: bytes, data: bytes) -> bytes:
        checksum = zlib.crc32(kind + data)
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", checksum)

    header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    rows = b"".join(b"\0" + b"\xff\0\0" * width for _ in range(height))
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"IDAT", zlib.compress(rows))
        + chunk(b"IEND", b"")
    )


def add(collection: Collection, note_type: str, deck: str, fields: list[str]) -> None:
    note = collection.new_note(collection.models.by_name(note_type))
    note.fields = fields + [""] * (len(note.fields) - len(fields))
    collection.add_note(note, collection.decks.id(deck))


def fill(collection: Collection) -> None:
    media = collection.media
    dot = media.write_data("red dot.png", png(4, 4))
    wide = media.write_data("wide.png", png(2000, 10))
    broken = media.write_data("broken.png", b"not an image")
    drawing = media.write_data("drawing.svg", b"<svg/>")

    add(collection, "Basic", "Lang::Spanish", ["hola<br>x &amp; y", "<b>hello</b>"])
    add(collection, "Basic", "Lang::Spanish", [f'<img src="{dot}">', "red [sound:a.mp3]"])
    add(collection, "Basic", "Lang::Spanish", ["wide", f'<img src="{wide}">'])
    add(collection, "Basic", "Lang::Spanish", ["broken", f'text <img src="{broken}">'])
    add(collection, "Basic", "Lang::Spanish", ["lost", f'<img src="{broken}">'])
    add(collection, "Basic", "Lang::Spanish", ["drawn", f'<img src="{drawing}">'])
    add(collection, "Basic (and reversed card)", "Lang::Spanish::Verbs", ["ser", "to be"])
    add(collection, "Cloze", "History", ["{{c1::Paris}} is in {{c2::France::country}}", "extra"])
    add(collection, "Basic (type in the answer)", "History", ["1789", "Revolution"])
    add(
        collection,
        "Image Occlusion",
        "Anatomy",
        ["{{c1::image-occlusion:rect:left=.1:top=.1:width=.2:height=.2}}", f'<img src="{dot}">'],
    )


def main() -> None:
    with tempfile.TemporaryDirectory() as folder:
        collection = Collection(os.path.join(folder, "collection.anki2"))
        fill(collection)
        collection.export_anki_package(
            out_path=os.path.join(HERE, "decks.apkg"),
            options=ExportAnkiPackageOptions(
                with_scheduling=False,
                with_deck_configs=False,
                with_media=True,
                legacy=False,
            ),
            limit=None,
        )
        collection.close()


if __name__ == "__main__":
    main()
