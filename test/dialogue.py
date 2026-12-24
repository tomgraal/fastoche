# Une fenêtre et sa boîte de dialogue, avec GTK 4. Sert à test/dialogues.sh.
import gi

gi.require_version("Gtk", "4.0")
from gi.repository import GLib, Gtk


def ouvrir(app):
    grande = Gtk.ApplicationWindow(application=app, title="grande")
    grande.set_default_size(900, 600)
    grande.present()

    def boite():
        b = Gtk.Dialog(title="boite", transient_for=grande, modal=True)
        b.set_default_size(300, 150)
        b.present()

    GLib.timeout_add(1500, boite)


app = Gtk.Application(application_id="essai.Dialogue")
app.connect("activate", ouvrir)
app.run()
