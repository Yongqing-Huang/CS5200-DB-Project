import os
import secrets
from contextlib import closing

from flask import Flask, redirect, render_template, request, session, url_for
from mysql.connector import Error as DatabaseError

from backend.database import get_connection

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY") or secrets.token_hex(32)


@app.get("/")
def home():
    return render_template("index.html")


@app.route("/customer/login", methods=["GET", "POST"])
def customer_login():
    try:
        with closing(get_connection()) as connection, closing(connection.cursor(dictionary=True)) as cursor:
            cursor.execute("""
                SELECT customer_id, first_name, last_name, email
                FROM Customer
                ORDER BY last_name, first_name, customer_id
            """)
            customers = cursor.fetchall()
    except DatabaseError:
        return render_template("customer/login.html", error="Could not load customers. Check the MySQL connection."), 503

    if request.method == "POST":
        selected = request.form.get("customer_id", type=int)
        for customer in customers:
            if customer["customer_id"] == selected:
                session["customer_id"] = selected
                session["customer_name"] = " ".join(filter(None, (customer["first_name"], customer["last_name"]))) or f"Customer {selected}"
                return redirect(url_for("customer_catalog"))
        return render_template("customer/login.html", customers=customers, error="Select a customer from the list."), 400

    return render_template("customer/login.html", customers=customers)


@app.get("/customer/catalog")
def customer_catalog():
    if "customer_id" not in session:
        return redirect(url_for("customer_login"))
    return render_template("customer/catalog.html")


@app.post("/customer/logout")
def customer_logout():
    session.pop("customer_id", None)
    session.pop("customer_name", None)
    return redirect(url_for("home"))


@app.get("/admin/dashboard")
def admin_dashboard():
    return render_template("admin/dashboard.html")


if __name__ == "__main__":
    app.run()
