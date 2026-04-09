#!/bin/bash
# Helper script to push project to GitHub

echo "========================================="
echo "Push Weather Pipeline to GitHub"
echo "========================================="
echo ""

# Check if git is initialized
if [ ! -d ".git" ]; then
    echo "Initializing git repository..."
    git init
    echo "✓ Git initialized"
else
    echo "✓ Git already initialized"
fi

echo ""
echo "Before pushing, you need to:"
echo "1. Create a new repository on GitHub.com"
echo "2. Name it something like: weather-pipeline"
echo "3. Don't initialize with README (we already have one)"
echo ""
read -p "Have you created a GitHub repository? (y/n): " answer

if [ "$answer" != "y" ]; then
    echo ""
    echo "Please create a repository first at: https://github.com/new"
    echo "Then run this script again!"
    exit 0
fi

echo ""
read -p "Enter your GitHub username: " username
read -p "Enter your repository name: " reponame

echo ""
echo "Setting up repository..."

# Add all files
git add .

# Check if there are changes to commit
if git diff-index --quiet HEAD --; then
    echo "✓ No new changes to commit"
else
    # Commit
    echo "Committing files..."
    git commit -m "Initial commit - Real-Time Weather Data Pipeline

- Airflow DAG for weather data collection
- Streamlit dashboard with interactive map
- Support for 28 Indian cities
- GitHub Codespaces configuration
- Documentation for deployment options"
    echo "✓ Changes committed"
fi

# Set main as default branch
git branch -M main

# Add remote (remove if exists)
git remote remove origin 2>/dev/null
git remote add origin "https://github.com/$username/$reponame.git"
echo "✓ Remote added: https://github.com/$username/$reponame.git"

echo ""
echo "Pushing to GitHub..."
git push -u origin main

echo ""
echo "========================================="
echo "✓ Successfully pushed to GitHub!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Go to: https://github.com/$username/$reponame"
echo "2. Click the green 'Code' button"
echo "3. Click 'Create codespace on main'"
echo "4. Wait 2-3 minutes for setup"
echo "5. In the terminal, run: ./start_codespaces.sh"
echo ""
echo "That's it! Your Airflow pipeline will be running in the cloud!"
