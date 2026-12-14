import pytest

from app import create_app
from app.invoices import invoice_total


def test_total_adds_vat():
    result = invoice_total([{"qty": 2, "unit_price": "10.00"}], vat_rate="0.15")
    assert result == {"subtotal": "20.00", "vat": "3.00", "total": "23.00"}


def test_rounding_is_half_up_not_float():
    # 3 x 0.10 is 0.30000000000000004 as a float; Decimal keeps it exact.
    # VAT of 0.0525 must round half-up to 0.05, and 0.125 to 0.13 (not banker's 0.12).
    result = invoice_total([{"qty": 3, "unit_price": 0.10}], vat_rate="0.175")
    assert result == {"subtotal": "0.30", "vat": "0.05", "total": "0.35"}
    assert invoice_total([{"qty": 1, "unit_price": "1.00"}], vat_rate="0.125")["vat"] == "0.13"


@pytest.mark.parametrize(
    "lines, rate",
    [
        ([{"qty": -1, "unit_price": "5"}], "0.15"),
        ([{"qty": 1, "unit_price": "-5"}], "0.15"),
        ([{"qty": 1, "unit_price": "5"}], "-0.15"),
    ],
)
def test_negative_values_rejected(lines, rate):
    with pytest.raises(ValueError):
        invoice_total(lines, vat_rate=rate)


def test_endpoint_returns_400_on_bad_input():
    client = create_app().test_client()
    resp = client.post("/invoices/total", json={"lines": [{"qty": "x"}]})
    assert resp.status_code == 400
    assert "error" in resp.get_json()


def test_endpoint_happy_path():
    client = create_app().test_client()
    resp = client.post("/invoices/total", json={"lines": [{"qty": 1, "unit_price": "99.99"}]})
    assert resp.status_code == 200
    assert resp.get_json() == {"subtotal": "99.99", "vat": "15.00", "total": "114.99"}
