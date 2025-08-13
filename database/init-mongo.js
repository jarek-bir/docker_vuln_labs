// MongoDB initialization for Blog Platform
db = db.getSiblingDB('blog');

// Create collections and insert sample data
db.createCollection('posts');
db.createCollection('users');
db.createCollection('comments');

// Sample blog posts
db.posts.insertMany([
    {
        title: "Jak skonfigurować Virtual Hosts w Nginx",
        slug: "nginx-virtual-hosts-config",
        content: "Virtual Hosts (vhosts) pozwalają na obsługę wielu domen na jednym serwerze. W tym artykule pokażemy jak prawidłowo je skonfigurować używając Nginx jako reverse proxy...",
        author: "Admin",
        authorId: ObjectId(),
        tags: ["nginx", "devops", "web-server"],
        status: "published",
        views: 1250,
        likes: 45,
        createdAt: new Date("2025-08-10"),
        updatedAt: new Date("2025-08-13")
    },
    {
        title: "Docker Compose w praktyce",
        slug: "docker-compose-praktyka",
        content: "Docker Compose to narzędzie do definiowania i uruchamiania aplikacji Docker składających się z wielu kontenerów. Sprawdźmy jak używać go w praktycznych projektach...",
        author: "DevOps Team",
        authorId: ObjectId(),
        tags: ["docker", "containers", "devops"],
        status: "published",
        views: 890,
        likes: 32,
        createdAt: new Date("2025-08-05"),
        updatedAt: new Date("2025-08-12")
    },
    {
        title: "SSL/TLS w środowisku deweloperskim",
        slug: "ssl-tls-development",
        content: "Konfiguracja SSL/TLS w środowisku deweloperskim może wydawać się skomplikowana, ale z odpowiednimi narzędziami staje się prosta...",
        author: "Security Team",
        authorId: ObjectId(),
        tags: ["ssl", "security", "development"],
        status: "draft",
        views: 0,
        likes: 0,
        createdAt: new Date("2025-08-13"),
        updatedAt: new Date("2025-08-13")
    }
]);

// Sample users
db.users.insertMany([
    {
        username: "admin",
        email: "admin@lab.local",
        role: "admin",
        displayName: "Administrator",
        bio: "System administrator and blog maintainer",
        avatar: "/images/admin-avatar.jpg",
        createdAt: new Date("2025-01-01"),
        lastLogin: new Date("2025-08-13")
    },
    {
        username: "devops",
        email: "devops@lab.local",
        role: "author",
        displayName: "DevOps Team",
        bio: "DevOps engineers sharing knowledge about infrastructure and automation",
        avatar: "/images/devops-avatar.jpg",
        createdAt: new Date("2025-02-15"),
        lastLogin: new Date("2025-08-12")
    },
    {
        username: "security",
        email: "security@lab.local",
        role: "author",
        displayName: "Security Team",
        bio: "Cybersecurity specialists focused on secure development practices",
        avatar: "/images/security-avatar.jpg",
        createdAt: new Date("2025-03-01"),
        lastLogin: new Date("2025-08-13")
    }
]);

// Sample comments
db.comments.insertMany([
    {
        postId: db.posts.findOne({slug: "nginx-virtual-hosts-config"})._id,
        author: "developer1",
        email: "dev1@example.com",
        content: "Świetny artykuł! Pomógł mi rozwiązać problem z konfiguracją reverse proxy.",
        status: "approved",
        createdAt: new Date("2025-08-11")
    },
    {
        postId: db.posts.findOne({slug: "docker-compose-praktyka"})._id,
        author: "student",
        email: "student@university.edu",
        content: "Czy możecie dodać więcej przykładów z bazami danych?",
        status: "approved",
        createdAt: new Date("2025-08-12")
    }
]);

// Create indexes for better performance
db.posts.createIndex({ "slug": 1 }, { unique: true });
db.posts.createIndex({ "status": 1, "createdAt": -1 });
db.posts.createIndex({ "tags": 1 });
db.users.createIndex({ "username": 1 }, { unique: true });
db.users.createIndex({ "email": 1 }, { unique: true });
db.comments.createIndex({ "postId": 1, "createdAt": -1 });
