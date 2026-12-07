"""
routes/listings.py — Farmer Harvest and Listing Management Blueprint
Adheres strictly to CLAUDE.md:
- Raw parameterized SQL (%s) only.
- No ORM.
- Role-based server-side authorization on every route.
"""

import os
from datetime import datetime
from functools import wraps
from flask import Blueprint, render_template, request, redirect, url_for, flash, abort, session
from db import query_one, query_all, execute

# -----------------------------------------------------------------------------
# Decorators
# -----------------------------------------------------------------------------
def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            flash('Please log in to access this page.', 'warning')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function


def role_required(*roles):
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if 'user_id' not in session:
                flash('Please log in to access this page.', 'warning')
                return redirect(url_for('login'))
            user = query_one("SELECT role FROM users WHERE user_id = %s", (session['user_id'],))
            if not user or user['role'] not in roles:
                abort(403)
            return f(*args, **kwargs)
        return decorated_function
    return decorator


# -----------------------------------------------------------------------------
# Blueprint
# -----------------------------------------------------------------------------
bp = Blueprint('farmer', __name__, url_prefix='/farmer')


# -----------------------------------------------------------------------------
# Helper Functions
# -----------------------------------------------------------------------------
def get_farmer_farms():
    """Return farms belonging to the logged-in farmer."""
    return query_all(
        "SELECT farm_id, farm_name, district, state, area_acres FROM farms WHERE farmer_id = %s ORDER BY farm_id DESC",
        (session['user_id'],)
    )


def get_farmer_harvests():
    """Return harvests belonging to the logged-in farmer's farms."""
    return query_all(
        """
        SELECT h.harvest_id, h.farm_id, h.crop_id, h.season, h.harvest_date,
               h.quantity_harvested_qtl, h.quantity_harvested_qtl AS quantity,
               f.farm_name, c.crop_name
        FROM harvests h
        JOIN farms f ON h.farm_id = f.farm_id
        JOIN crops c ON h.crop_id = c.crop_id
        WHERE f.farmer_id = %s
        ORDER BY h.harvest_id DESC
        """,
        (session['user_id'],)
    )


def get_all_crops():
    """Return all crops from master catalogue."""
    return query_all("SELECT crop_id, crop_name, category FROM crops ORDER BY crop_name")


def get_farmer_listings():
    """Return all listings for the logged-in farmer with joined harvest, farm, crop, and quality info."""
    return query_all(
        """
        SELECT l.listing_id, l.title, l.variety, l.price_per_qtl,
               l.available_qty_qtl, l.status,
               h.harvest_id, f.farm_name, c.crop_name,
               h.quantity_harvested_qtl AS harvest_quantity,
               gq.grade, gq.moisture_percent, gq.purity_percent,
               (SELECT COUNT(*) FROM order_items oi WHERE oi.listing_id = l.listing_id) AS order_count
        FROM listings l
        JOIN harvests h ON l.harvest_id = h.harvest_id
        JOIN farms f ON h.farm_id = f.farm_id
        JOIN crops c ON h.crop_id = c.crop_id
        LEFT JOIN grain_quality gq ON l.listing_id = gq.listing_id
        WHERE l.farmer_id = %s
        ORDER BY l.listing_id DESC
        """,
        (session['user_id'],)
    )


def deduce_crop_id(title, variety):
    """Auto-detect crop_id from title or variety keywords."""
    combined = f"{title or ''} {variety or ''}".lower()
    crops = query_all("SELECT crop_id, crop_name FROM crops")
    for c in crops:
        cname = c['crop_name'].lower()
        if cname in combined:
            return c['crop_id']
    # Common mappings
    if 'wheat' in combined or 'sharbati' in combined:
        return 1
    if 'rice' in combined or 'basmati' in combined:
        return 2
    if 'maize' in combined or 'corn' in combined:
        return 3
    if 'chana' in combined or 'chickpea' in combined:
        return 4
    if 'mustard' in combined or 'sarson' in combined:
        return 5
    return crops[0]['crop_id'] if crops else 1


# -----------------------------------------------------------------------------
# Routes
# -----------------------------------------------------------------------------
@bp.route('/listings')
@login_required
@role_required('farmer')
def listings_list():
    listings = []
    try:
        listings = get_farmer_listings()
    except Exception as exc:
        flash('Could not load listings from database.', 'error')
    return render_template('farmer_listings.html', listings=listings)


@bp.route('/listings/add', methods=['GET', 'POST'])
@login_required
@role_required('farmer')
def listings_add():
    farmer_farms = get_farmer_farms()
    crops = get_all_crops()
    harvests = get_farmer_harvests()

    if request.method == 'POST':
        farm_id = request.form.get('farm_id')
        title = request.form.get('title', '').strip()
        variety = request.form.get('variety', '').strip()
        price_per_qtl = request.form.get('price_per_qtl')
        available_qty = request.form.get('available_qty_qtl')
        season = request.form.get('season', '').strip() or 'Rabi 2026'
        harvest_date = request.form.get('harvest_date', '').strip() or str(datetime.now().date())
        quantity = request.form.get('quantity', '').strip()
        moisture = request.form.get('moisture_content_percent', '').strip()
        grade = request.form.get('grade', '').strip() or 'Grade A'
        purity = request.form.get('purity_percent', '').strip()
        status = request.form.get('status', 'active')

        errors = []
        if not farm_id:
            errors.append('Please select an origin farm parcel.')
        if not title:
            errors.append('Listing title is required.')
        if not variety:
            errors.append('Crop variety is required.')

        price_val = 0.0
        try:
            price_val = float(price_per_qtl)
            if price_val <= 0:
                errors.append('Listing price per quintal must be greater than zero.')
        except (ValueError, TypeError):
            errors.append('Invalid unit price format.')

        avail_qty_val = 0.0
        try:
            avail_qty_val = float(available_qty)
            if avail_qty_val < 0:
                errors.append('Offered quantity cannot be negative.')
        except (ValueError, TypeError):
            errors.append('Invalid available quantity format.')

        harvest_qty_val = avail_qty_val
        if quantity:
            try:
                harvest_qty_val = float(quantity)
                if harvest_qty_val <= 0:
                    errors.append('Harvest quantity must be greater than zero.')
            except (ValueError, TypeError):
                errors.append('Invalid total harvest quantity.')

        if avail_qty_val > harvest_qty_val:
            errors.append('Offered marketplace quantity cannot exceed total harvested quantity.')

        # Verify farm ownership
        farm = None
        if farm_id:
            farm = query_one(
                "SELECT farm_id FROM farms WHERE farm_id = %s AND farmer_id = %s",
                (farm_id, session['user_id'])
            )
            if not farm:
                errors.append('Selected farm parcel does not belong to your account.')

        # Quality assays validation
        moisture_val = None
        if moisture:
            try:
                moisture_val = float(moisture)
                if not (0 <= moisture_val <= 100):
                    errors.append('Moisture percentage must be between 0 and 100.')
            except ValueError:
                errors.append('Invalid moisture percentage.')

        purity_val = None
        if purity:
            try:
                purity_val = float(purity)
                if not (0 <= purity_val <= 100):
                    errors.append('Purity percentage must be between 0 and 100.')
            except ValueError:
                errors.append('Invalid purity percentage.')

        if errors:
            for err in errors:
                flash(err, 'error')
            return render_template(
                'farm_listing_form.html',
                edit=False,
                farms=farmer_farms,
                crops=crops,
                harvests=harvests,
                farm_id=int(farm_id) if farm_id and farm_id.isdigit() else None,
                title=title,
                variety=variety,
                price_per_qtl=price_per_qtl,
                available_qty=available_qty,
                season=season,
                harvest_date=harvest_date,
                quantity=quantity,
                moisture=moisture,
                grade=grade,
                purity=purity
            )

        try:
            # 1. Deduce crop ID
            crop_id = deduce_crop_id(title, variety)

            # 2. Insert Harvest record
            harvest_id = execute(
                """
                INSERT INTO harvests (farm_id, crop_id, season, harvest_date, quantity_harvested_qtl)
                VALUES (%s, %s, %s, %s, %s)
                """,
                (farm_id, crop_id, season, harvest_date, harvest_qty_val)
            )

            # 3. Insert Listing record
            listing_id = execute(
                """
                INSERT INTO listings (harvest_id, farmer_id, title, variety, price_per_qtl, available_qty_qtl, status)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
                """,
                (harvest_id, session['user_id'], title, variety, price_val, avail_qty_val, status)
            )

            # 4. Insert Grain Quality record
            execute(
                """
                INSERT INTO grain_quality (listing_id, moisture_percent, grade, purity_percent, inspection_status, inspection_date)
                VALUES (%s, %s, %s, %s, %s, CURRENT_DATE)
                """,
                (listing_id, moisture_val, grade, purity_val, 'reviewed' if grade else 'pending')
            )

            flash(f'Listing "{title}" published successfully to the marketplace!', 'success')
            return redirect(url_for('farmer.listings_list'))
        except Exception as exc:
            flash('Failed to publish listing due to a database error.', 'error')
            return redirect(url_for('farmer.listings_list'))

    # GET request
    prefill_harvest_id = request.args.get('harvest_id')
    prefill_harvest = None
    if prefill_harvest_id:
        prefill_harvest = query_one(
            """
            SELECT h.*, f.farm_name, c.crop_name
            FROM harvests h
            JOIN farms f ON h.farm_id = f.farm_id
            JOIN crops c ON h.crop_id = c.crop_id
            WHERE h.harvest_id = %s AND f.farmer_id = %s
            """,
            (prefill_harvest_id, session['user_id'])
        )

    return render_template(
        'farm_listing_form.html',
        edit=False,
        farms=farmer_farms,
        crops=crops,
        harvests=harvests,
        farm_id=prefill_harvest['farm_id'] if prefill_harvest else (farmer_farms[0]['farm_id'] if farmer_farms else None),
        season=prefill_harvest['season'] if prefill_harvest else 'Rabi 2026',
        harvest_date=str(prefill_harvest['harvest_date']) if prefill_harvest and prefill_harvest.get('harvest_date') else '',
        quantity=prefill_harvest['quantity_harvested_qtl'] if prefill_harvest else '',
        title=f"{prefill_harvest['crop_name']} Lot" if prefill_harvest else '',
        variety='',
        price_per_qtl='',
        available_qty=prefill_harvest['quantity_harvested_qtl'] if prefill_harvest else '',
        moisture='11.5',
        grade='Grade A',
        purity='99.0'
    )


@bp.route('/listings/<int:listing_id>/edit', methods=['GET', 'POST'])
@login_required
@role_required('farmer')
def listings_edit(listing_id):
    listing = query_one(
        """
        SELECT l.*, h.farm_id, h.season, h.harvest_date, h.quantity_harvested_qtl, h.crop_id,
               gq.moisture_percent, gq.grade, gq.purity_percent
        FROM listings l
        JOIN harvests h ON l.harvest_id = h.harvest_id
        LEFT JOIN grain_quality gq ON l.listing_id = gq.listing_id
        WHERE l.listing_id = %s AND l.farmer_id = %s
        """,
        (listing_id, session['user_id'])
    )
    if not listing:
        abort(404)

    farmer_farms = get_farmer_farms()
    crops = get_all_crops()
    harvests = get_farmer_harvests()

    if request.method == 'POST':
        title = request.form.get('title', '').strip()
        variety = request.form.get('variety', '').strip()
        price_per_qtl = request.form.get('price_per_qtl')
        available_qty = request.form.get('available_qty_qtl')
        season = request.form.get('season', '').strip()
        harvest_date = request.form.get('harvest_date', '').strip()
        quantity = request.form.get('quantity', '').strip()
        moisture = request.form.get('moisture_content_percent', '').strip()
        grade = request.form.get('grade', '').strip()
        purity = request.form.get('purity_percent', '').strip()
        status = request.form.get('status', 'active')

        errors = []
        if not title:
            errors.append('Listing title is required.')
        if not variety:
            errors.append('Crop variety is required.')

        try:
            price_val = float(price_per_qtl)
            if price_val <= 0:
                errors.append('Price per quintal must be greater than zero.')
        except (ValueError, TypeError):
            errors.append('Invalid unit price format.')

        try:
            avail_qty_val = float(available_qty)
            if avail_qty_val < 0:
                errors.append('Available quantity cannot be negative.')
        except (ValueError, TypeError):
            errors.append('Invalid available quantity format.')

        if errors:
            for err in errors:
                flash(err, 'error')
            return render_template(
                'farm_listing_form.html',
                edit=True,
                listing=listing,
                farms=farmer_farms,
                crops=crops,
                harvests=harvests,
                farm_id=listing['farm_id'],
                title=title,
                variety=variety,
                price_per_qtl=price_per_qtl,
                available_qty=available_qty,
                season=season,
                harvest_date=harvest_date,
                quantity=quantity,
                moisture=moisture,
                grade=grade,
                purity=purity
            )

        new_status = 'sold_out' if avail_qty_val == 0 else status

        # Update listing
        execute(
            """
            UPDATE listings
            SET title = %s, variety = %s, price_per_qtl = %s, available_qty_qtl = %s, status = %s
            WHERE listing_id = %s AND farmer_id = %s
            """,
            (title, variety, price_val, avail_qty_val, new_status, listing_id, session['user_id'])
        )

        # Update harvest if harvest_id present
        if listing.get('harvest_id'):
            try:
                h_qty = float(quantity) if quantity else float(listing.get('quantity_harvested_qtl') or avail_qty_val)
                execute(
                    """
                    UPDATE harvests
                    SET season = %s, harvest_date = %s, quantity_harvested_qtl = %s
                    WHERE harvest_id = %s
                    """,
                    (season or listing.get('season'), harvest_date or listing.get('harvest_date'), h_qty, listing['harvest_id'])
                )
            except Exception:
                pass

        # Update or insert quality metrics
        moisture_val = float(moisture) if moisture else None
        purity_val = float(purity) if purity else None
        existing_gq = query_one("SELECT quality_id FROM grain_quality WHERE listing_id = %s", (listing_id,))
        if existing_gq:
            execute(
                """
                UPDATE grain_quality
                SET moisture_percent = %s, grade = %s, purity_percent = %s
                WHERE listing_id = %s
                """,
                (moisture_val, grade, purity_val, listing_id)
            )
        else:
            execute(
                """
                INSERT INTO grain_quality (listing_id, moisture_percent, grade, purity_percent, inspection_status, inspection_date)
                VALUES (%s, %s, %s, %s, %s, CURRENT_DATE)
                """,
                (listing_id, moisture_val, grade, purity_val, 'reviewed' if grade else 'pending')
            )

        flash('Listing parameters updated successfully.', 'success')
        return redirect(url_for('farmer.listings_list'))

    # GET request
    return render_template(
        'farm_listing_form.html',
        edit=True,
        listing=listing,
        farms=farmer_farms,
        crops=crops,
        harvests=harvests,
        farm_id=listing['farm_id'],
        title=listing['title'],
        variety=listing['variety'],
        price_per_qtl=listing['price_per_qtl'],
        available_qty=listing['available_qty_qtl'],
        season=listing.get('season', ''),
        harvest_date=str(listing.get('harvest_date') or ''),
        quantity=listing.get('quantity_harvested_qtl', ''),
        moisture=listing.get('moisture_percent', ''),
        grade=listing.get('grade', ''),
        purity=listing.get('purity_percent', '')
    )
