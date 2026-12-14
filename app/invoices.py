"""Invoice total and VAT calculation endpoints."""

from decimal import ROUND_HALF_UP, Decimal, InvalidOperation

from flask import Blueprint, jsonify, request

bp = Blueprint("invoices", __name__, url_prefix="/invoices")
TWO_PLACES = Decimal("0.01")


def _money(value) -> Decimal:
    # str() first, so a float such as 0.1 becomes Decimal("0.1"), not 0.1000000000000000055...
    return Decimal(str(value))


def invoice_total(lines: list[dict], vat_rate: str = "0.15") -> dict:
    """Return subtotal, VAT and total for a list of {qty, unit_price} lines.

    Money is handled as Decimal and rounded half-up to two places, because
    binary floats cause off-by-one-cent errors that customers notice.
    """
    try:
        rate = _money(vat_rate)
        priced = [(_money(line["qty"]), _money(line["unit_price"])) for line in lines]
    except (KeyError, InvalidOperation, TypeError) as exc:
        raise ValueError("each line needs numeric 'qty' and 'unit_price'") from exc

    if rate < 0 or any(qty < 0 or price < 0 for qty, price in priced):
        raise ValueError("quantities, prices and VAT rate must not be negative")

    subtotal = sum((qty * price for qty, price in priced), Decimal(0))
    subtotal = subtotal.quantize(TWO_PLACES, rounding=ROUND_HALF_UP)
    vat = (subtotal * rate).quantize(TWO_PLACES, rounding=ROUND_HALF_UP)
    return {"subtotal": str(subtotal), "vat": str(vat), "total": str(subtotal + vat)}


@bp.post("/total")
def total():
    payload = request.get_json(silent=True) or {}
    try:
        result = invoice_total(payload.get("lines", []), payload.get("vat_rate", "0.15"))
    except ValueError as err:
        return jsonify(error=str(err)), 400
    return jsonify(result)
