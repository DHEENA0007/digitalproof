import os
from reportlab.lib.pagesizes import letter, landscape
from reportlab.pdfgen import canvas
from reportlab.lib import colors
from django.conf import settings

def generate_certificate_pdf(user_name, event_title, date_str, cert_id, organizer_name="Organizer"):
    filename = f"cert_{cert_id}.pdf"
    media_path = os.path.join(settings.MEDIA_ROOT, 'certificates')
    if not os.path.exists(media_path):
        os.makedirs(media_path)
    
    filepath = os.path.join(media_path, filename)
    
    # Setup Canvas
    page_width, page_height = landscape(letter)
    c = canvas.Canvas(filepath, pagesize=landscape(letter))
    
    # --- DESIGN CONSTANTS ---
    primary_color = colors.HexColor('#1A237E') # Dark Blue
    accent_color = colors.HexColor('#FFD700')  # Gold
    text_color = colors.HexColor('#333333')
    
    # --- BORDER ---
    # Outer thin border
    c.setStrokeColor(primary_color)
    c.setLineWidth(3)
    c.rect(10, 10, page_width - 20, page_height - 20)
    
    # Inner thick gold border
    c.setStrokeColor(accent_color)
    c.setLineWidth(10)
    c.rect(25, 25, page_width - 50, page_height - 50)
    
    # Corner Decorations (Simple circles)
    c.setFillColor(primary_color)
    c.circle(25, 25, 8, fill=1, stroke=0)
    c.circle(page_width-25, 25, 8, fill=1, stroke=0)
    c.circle(25, page_height-25, 8, fill=1, stroke=0)
    c.circle(page_width-25, page_height-25, 8, fill=1, stroke=0)

    # --- HEADER ---
    c.setFillColor(primary_color)
    c.setFont("Helvetica-Bold", 42)
    c.drawCentredString(page_width / 2.0, page_height - 100, "CERTIFICATE")
    
    c.setFillColor(accent_color)
    c.setFont("Helvetica-Bold", 18)
    c.drawCentredString(page_width / 2.0, page_height - 125, "OF APPRECIATION")
    
    # --- BODY ---
    c.setFillColor(text_color)
    c.setFont("Helvetica-Oblique", 16)
    c.drawCentredString(page_width / 2.0, page_height - 180, "This certificate is proudly presented to")
    
    # Recipient Name - Underlined
    c.setFillColor(primary_color)
    c.setFont("Helvetica-Bold", 36)
    c.drawCentredString(page_width / 2.0, page_height - 240, user_name.upper())
    c.setStrokeColor(accent_color)
    c.setLineWidth(2)
    c.line(page_width/2.0 - 150, page_height - 250, page_width/2.0 + 150, page_height - 250)

    c.setFillColor(text_color)
    c.setFont("Helvetica", 16)
    c.drawCentredString(page_width / 2.0, page_height - 290, "For successfully completing the event")
    
    # Event Title
    c.setFillColor(colors.black)
    c.setFont("Helvetica-Bold", 28)
    c.drawCentredString(page_width / 2.0, page_height - 340, event_title)
    
    c.setFont("Helvetica", 14)
    c.drawCentredString(page_width / 2.0, page_height - 380, f"Date Issued: {date_str}")

    # --- FOOTER / SIGNATURES ---
    left_center = 200
    right_center = page_width - 200
    
    # Left Signature (Organizer)
    c.setStrokeColor(text_color)
    c.setLineWidth(1)
    c.line(left_center - 100, 100, left_center + 100, 100) # Signature Line
    
    c.setFont("Helvetica-Oblique", 14)
    c.drawCentredString(left_center, 110, organizer_name) # Organizer Name
    
    c.setFont("Helvetica-Bold", 12)
    c.drawCentredString(left_center, 80, "Organizer")
    
    # Right Signature (Director)
    c.line(right_center - 100, 100, right_center + 100, 100)
    
    c.setFont("Helvetica-Oblique", 14)
    c.drawCentredString(right_center, 110, "DigitalProof Director")
    
    c.setFont("Helvetica-Bold", 12)
    c.drawCentredString(right_center, 80, "Director")
    
    # --- VERIFICATION ID ---
    c.setFillColor(colors.grey)
    c.setFont("Courier", 10)
    c.drawCentredString(page_width / 2.0, 50, f"Verification ID: {cert_id}")
    # c.drawCentredString(page_width / 2.0, 28, "Verify at: digitalproof.app/verify") # Removed
    
    c.save()
    return os.path.join('certificates', filename)
