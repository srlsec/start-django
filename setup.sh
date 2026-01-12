#!/bin/bash

# ============================================
# SIMPLE DJANGO STRUCTURE CREATOR - MANUAL METHOD
# Creates the exact structure without Django app creation issues
# ============================================

echo "=========================================="
echo "   DJANGO PROJECT STRUCTURE CREATOR"
echo "=========================================="

echo ""
read -p "Project name (e.g., Instagram): " PROJECT_NAME
read -p "Apps (space separated): " APPS

# Convert to lowercase
SUBPROJECT_NAME=$(echo "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]')

echo ""
echo "Creating $PROJECT_NAME..."

# ============================================
# STEP 1: CREATE ALL DIRECTORIES
# ============================================

mkdir -p $PROJECT_NAME
cd $PROJECT_NAME

echo "Creating main directories..."
mkdir -p backups docker docs logs media nginx scripts temp

echo "Creating sub-project structure..."
mkdir -p $SUBPROJECT_NAME/{backend,frontend/src}
mkdir -p $SUBPROJECT_NAME/backend/{apps,config,scripts,static/{css,images,js},utils,templates}

echo "✓ Directory structure created"

# ============================================
# STEP 2: SETUP VIRTUAL ENVIRONMENT
# ============================================

echo "Setting up Python virtual environment..."
python3 -m venv venv
source venv/bin/activate

echo "Installing Django..."
pip install --upgrade pip > /dev/null 2>&1
pip install django > /dev/null 2>&1

echo "✓ Virtual environment and Django installed"

# ============================================
# STEP 3: CREATE DJANGO PROJECT
# ============================================

echo "Creating Django project..."
cd $SUBPROJECT_NAME/backend
django-admin startproject config .

echo "✓ Django project created"

# ============================================
# STEP 4: MANUALLY CREATE APP FILES
# ============================================

echo "Creating Django apps manually..."

for APP in $APPS; do
    echo "Creating app: $APP"
    
    # Create app directory
    mkdir -p apps/$APP
    
    # Create all Django app files manually
    cat > apps/$APP/__init__.py << 'EOF'
# Django app: $APP
EOF
    
    cat > apps/$APP/admin.py << 'EOF'
from django.contrib import admin

# Register your models here
EOF
    
    cat > apps/$APP/apps.py << 'EOF'
from django.apps import AppConfig

class $(echo ${APP^})Config(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'apps.$APP'
EOF
    
    cat > apps/$APP/models.py << 'EOF'
from django.db import models

# Create your models here
EOF
    
    cat > apps/$APP/views.py << 'EOF'
from django.shortcuts import render
from django.http import HttpResponse

def index(request):
    return HttpResponse("Hello from $APP app")
EOF
    
    cat > apps/$APP/tests.py << 'EOF'
from django.test import TestCase

# Create your tests here
EOF
    
    # Create migrations directory
    mkdir -p apps/$APP/migrations
    touch apps/$APP/migrations/__init__.py
    
    # Create templates directory
    mkdir -p apps/$APP/templates
    
    # Create urls.py
    cat > apps/$APP/urls.py << 'EOF'
from django.urls import path
from . import views

app_name = '$APP'

urlpatterns = [
    path('', views.index, name='index'),
]
EOF
    
    echo "✓ Created $APP app"
done

# ============================================
# STEP 5: CREATE OTHER FILES
# ============================================

echo "Creating additional files..."

# Create empty files
touch utils/__init__.py
touch scripts/__init__.py
touch static/css/style.css
touch static/js/main.js
touch templates/base.html

# Create basic CSS
cat > static/css/style.css << 'EOF'
/* Custom CSS for $PROJECT_NAME */
body {
    font-family: Arial, sans-serif;
    margin: 0;
    padding: 0;
}
EOF

# Create basic JS
cat > static/js/main.js << 'EOF'
// Custom JavaScript for $PROJECT_NAME
console.log('$PROJECT_NAME loaded');
EOF

# Create base template
cat > templates/base.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{% block title %}$PROJECT_NAME{% endblock %}</title>
    <link rel="stylesheet" href="/static/css/style.css">
    {% block extra_css %}{% endblock %}
</head>
<body>
    <nav>
        <a href="/">Home</a>
        <a href="/admin/">Admin</a>
    </nav>
    
    <main>
        {% block content %}
        {% endblock %}
    </main>
    
    <script src="/static/js/main.js"></script>
    {% block extra_js %}{% endblock %}
</body>
</html>
EOF

echo "✓ Additional files created"

# ============================================
# STEP 6: CREATE REQUIREMENTS AND GITIGNORE
# ============================================

echo "Creating requirements.txt and .gitignore..."
cd ../..
pip freeze > requirements.txt

cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
env/
ENV/
env.bak/
venv.bak/

# Django
*.log
*.sqlite3
db.sqlite3
db.sqlite3-journal
media/
staticfiles/

# Environments
.env
.env.local
.env.*.local

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db
EOF

echo "✓ Configuration files created"

# ============================================
# STEP 7: RUN MIGRATIONS
# ============================================

echo "Running Django migrations..."
cd $SUBPROJECT_NAME/backend
python manage.py makemigrations > /dev/null 2>&1
python manage.py migrate > /dev/null 2>&1

echo "✓ Migrations completed"

# ============================================
# FINAL OUTPUT
# ============================================

deactivate

echo ""
echo "=========================================="
echo "   PROJECT CREATED SUCCESSFULLY!"
echo "=========================================="
echo ""
echo "Project: $PROJECT_NAME"
echo "Sub-project: $SUBPROJECT_NAME/"
echo "Apps: $APPS"
echo ""
echo "Structure created:"
echo "$(pwd | xargs basename)/"
echo "├── backups/"
echo "├── docker/"
echo "├── docs/"
echo "├── $SUBPROJECT_NAME/"
echo "│   ├── backend/"
echo "│   │   ├── apps/"
for APP in $APPS; do
    echo "│   │   │   ├── $APP/"
    echo "│   │   │   │   ├── migrations/"
    echo "│   │   │   │   ├── templates/"
    echo "│   │   │   │   ├── __init__.py"
    echo "│   │   │   │   ├── admin.py"
    echo "│   │   │   │   ├── apps.py"
    echo "│   │   │   │   ├── models.py"
    echo "│   │   │   │   ├── tests.py"
    echo "│   │   │   │   ├── views.py"
    echo "│   │   │   │   └── urls.py"
done
echo "│   │   ├── config/"
echo "│   │   ├── static/"
echo "│   │   ├── utils/"
echo "│   │   └── templates/"
echo "│   └── frontend/"
echo "│       └── src/"
echo "├── logs/"
echo "├── media/"
echo "├── nginx/"
echo "├── scripts/"
echo "├── temp/"
echo "└── venv/"
echo ""
echo "=========================================="
echo "   NEXT STEPS:"
echo "=========================================="
echo "1. Add apps to INSTALLED_APPS:"
echo "   Edit $SUBPROJECT_NAME/backend/config/settings.py"
echo "   Add: 'apps.core', 'apps.posts' to INSTALLED_APPS"
echo ""
echo "2. Start the development server:"
echo "   cd $SUBPROJECT_NAME/backend"
echo "   source ../../venv/bin/activate"
echo "   python manage.py runserver"
echo ""
echo "3. Create superuser (optional):"
echo "   python manage.py createsuperuser"
echo ""
echo "✅ Done! Your Django project is ready."