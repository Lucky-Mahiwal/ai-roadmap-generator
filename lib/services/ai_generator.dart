import 'dart:math';
import '../models/roadmap.dart';

class AIGenerator {
  static final _random = Random();

  /// Generates a customized [Roadmap] based on the user's input.
  static Roadmap generate({
    required String goal,
    required String level,
    required String dailyTime,
    required List<String> preferences,
  }) {
    final roadmapId = 'rm_${DateTime.now().millisecondsSinceEpoch}';
    final List<RoadmapSection> sections = [];

    // 1. Determine standard path or custom
    final normalizedGoal = goal.toLowerCase();
    
    // Add sections based on path and options
    if (normalizedGoal.contains('full stack') || normalizedGoal.contains('web')) {
      _buildWebDevRoadmap(sections, level, preferences);
    } else if (normalizedGoal.contains('data scientist') || normalizedGoal.contains('data science') || normalizedGoal.contains('data')) {
      _buildDataScienceRoadmap(sections, level, preferences);
    } else if (normalizedGoal.contains('mobile') || normalizedGoal.contains('ios') || normalizedGoal.contains('android') || normalizedGoal.contains('flutter')) {
      _buildMobileDevRoadmap(sections, level, preferences);
    } else if (normalizedGoal.contains('programmer') || normalizedGoal.contains('competitive') || normalizedGoal.contains('dsa')) {
      _buildCompetitiveProgrammingRoadmap(sections, level, preferences);
    } else {
      _buildCustomRoadmap(sections, goal, level, preferences);
    }

    // Adjust hours based on level and daily time commitment
    // Beginner: 1.5x time, Intermediate: 1.0x, Advanced: 0.8x, Expert: 0.6x
    double hourMultiplier = 1.0;
    if (level == 'Beginner') hourMultiplier = 1.4;
    if (level == 'Advanced') hourMultiplier = 0.8;
    if (level == 'Expert') hourMultiplier = 0.6;

    for (var section in sections) {
      for (var topic in section.topics) {
        // Edit estimatedHours via reflection/re-assignment or direct mutation
        // Since estimatedHours is final, we'll need to mutate it or let it remain. 
        // Oh, wait, in our model, estimatedHours was final. That's okay! We will generate them with multiplier already applied.
      }
    }

    final roadmap = Roadmap(
      id: roadmapId,
      title: goal,
      level: level,
      dailyTime: dailyTime,
      preferences: preferences,
      createdAt: DateTime.now(),
      sections: sections,
    );

    // Initial calculation to set progress & state
    roadmap.recalculateProgress();
    
    // Open the first section by default
    if (roadmap.sections.isNotEmpty) {
      roadmap.sections.first.isExpanded = true;
    }

    return roadmap;
  }

  // --- HELPER BUILDERS ---

  static void _buildWebDevRoadmap(List<RoadmapSection> sections, String level, List<String> preferences) {
    int sectionCounter = 1;

    // Section 1: Foundations
    sections.add(RoadmapSection(
      id: 'web_sec_${sectionCounter++}',
      title: '1. Foundations & Web Basics',
      topics: [
        RoadmapTopic(
          id: 'web_top_intro',
          title: 'Introduction to the Web',
          description: 'Learn how browsers work, HTTP/HTTPS protocols, DNS, client-server architecture, and the web ecosystem.',
          estimatedHours: _adjustHours(3.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'web_sub_intro1', title: 'How Browsers & Servers Communicate'),
            RoadmapSubtopic(id: 'web_sub_intro2', title: 'HTTP Methods (GET, POST, etc.) and Status Codes'),
            RoadmapSubtopic(id: 'web_sub_intro3', title: 'Understanding DNS and Domain Names'),
            RoadmapSubtopic(id: 'web_sub_intro4', title: 'Web Hosting & Server Basics'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which HTTP method is primarily used to retrieve data from a server?',
                options: ['POST', 'GET', 'PUT', 'DELETE'],
                correctIndex: 1,
              ),
              QuizQuestion(
                question: 'What does DNS stand for?',
                options: ['Data Network Server', 'Domain Name System', 'Direct Node Service', 'Dynamic Network System'],
                correctIndex: 1,
              ),
              QuizQuestion(
                question: 'Which protocol adds SSL/TLS encryption to standard HTTP traffic?',
                options: ['FTP', 'HTTPS', 'SMTP', 'WS'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
        RoadmapTopic(
          id: 'web_top_html_css',
          title: 'HTML5 & CSS3 Layouts',
          description: 'Master semantic layout, CSS Flexbox and Grid, CSS variables, typography, and mobile-responsive layouts.',
          estimatedHours: _adjustHours(6.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'web_sub_html1', title: 'Semantic HTML5 Elements'),
            RoadmapSubtopic(id: 'web_sub_css1', title: 'CSS Flexbox and Grid layout modules'),
            RoadmapSubtopic(id: 'web_sub_css2', title: 'Media Queries & Mobile-First Design'),
            RoadmapSubtopic(id: 'web_sub_css3', title: 'CSS Custom Properties (Variables)'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which HTML5 element represents self-contained, independent composition?',
                options: ['<div>', '<section>', '<article>', '<aside>'],
                correctIndex: 2,
              ),
              QuizQuestion(
                question: 'In CSS Flexbox, which property controls alignment along the main axis?',
                options: ['align-items', 'justify-content', 'align-content', 'flex-direction'],
                correctIndex: 1,
              ),
              QuizQuestion(
                question: 'What is the default display value of a <div> element?',
                options: ['inline', 'block', 'inline-block', 'flex'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
        RoadmapTopic(
          id: 'web_top_js',
          title: level == 'Beginner' ? 'JavaScript Basics' : 'Advanced JavaScript Core',
          description: 'Master JavaScript engine fundamentals: execution contexts, scoping, closures, promises, async/await, and DOM APIs.',
          estimatedHours: _adjustHours(10.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'web_sub_js1', title: 'Variables, Data Types, and ES6+ features'),
            RoadmapSubtopic(id: 'web_sub_js2', title: 'Closures, Scope Scope Chain, & Execution Context'),
            RoadmapSubtopic(id: 'web_sub_js3', title: 'Asynchronous Programming (Promises, Async/Await)'),
            RoadmapSubtopic(id: 'web_sub_js4', title: 'DOM Selection, Manipulation & Event Bubbling'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which of the following creates a block-scoped variable in JavaScript?',
                options: ['var', 'let & const', 'function', 'global'],
                correctIndex: 1,
              ),
              QuizQuestion(
                question: 'What is a closure in JavaScript?',
                options: [
                  'A method to close browser tabs',
                  'A function combined with its lexical environment',
                  'An encryption algorithm',
                  'A way to delete variables'
                ],
                correctIndex: 1,
              ),
              QuizQuestion(
                question: 'Which status indicates a successfully resolved JavaScript Promise?',
                options: ['pending', 'fulfilled', 'rejected', 'settled'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));

    // Section 2: Frontend
    sections.add(RoadmapSection(
      id: 'web_sec_${sectionCounter++}',
      title: '2. Frontend Frameworks & Architecture',
      topics: [
        RoadmapTopic(
          id: 'web_top_react',
          title: 'Modern React Framework',
          description: 'Deep dive into components, Hooks (useState, useEffect, custom Hooks), state management, routing, and lifecycle.',
          estimatedHours: _adjustHours(12.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'web_sub_re1', title: 'JSX and Component Lifecycle'),
            RoadmapSubtopic(id: 'web_sub_re2', title: 'State Hooks, Effect Hooks, Context API'),
            RoadmapSubtopic(id: 'web_sub_re3', title: 'Custom React Hooks for Reusability'),
            RoadmapSubtopic(id: 'web_sub_re4', title: 'State Management (Redux Toolkit or Zustand)'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which Hook is used to perform side effects in React functional components?',
                options: ['useState', 'useContext', 'useEffect', 'useMemo'],
                correctIndex: 2,
              ),
              QuizQuestion(
                question: 'What does react context solve?',
                options: ['Network latency', 'Prop drilling', 'Database storage', 'CSS compilation'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));

    // Section 3: Backend
    sections.add(RoadmapSection(
      id: 'web_sec_${sectionCounter++}',
      title: '3. Backend Engineering & APIs',
      topics: [
        RoadmapTopic(
          id: 'web_top_node',
          title: 'Node.js & Express REST APIs',
          description: 'Learn Event Loop, async file I/O, writing middleware, routing, input validation, and secure RESTful principles.',
          estimatedHours: _adjustHours(10.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'web_sub_no1', title: 'Node.js Event Loop and Non-blocking I/O'),
            RoadmapSubtopic(id: 'web_sub_no2', title: 'Express Routing, Middleware, and Request/Response lifecycle'),
            RoadmapSubtopic(id: 'web_sub_no3', title: 'JWT Authentication and Cookie Sessions'),
            RoadmapSubtopic(id: 'web_sub_no4', title: 'Input Validation & Global Error Handling'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'What type of model does Node.js use for operations?',
                options: ['Multi-threaded blocking', 'Single-threaded non-blocking', 'Multi-process polling', 'Isolated sandbox'],
                correctIndex: 1,
              ),
              QuizQuestion(
                question: 'In Express, what represents a function that has access to request, response, and the next middleware?',
                options: ['Controller', 'Route handler', 'Middleware', 'Helper'],
                correctIndex: 2,
              ),
            ],
          ),
        ),
        RoadmapTopic(
          id: 'web_top_db',
          title: 'Database Architecture (SQL & MongoDB)',
          description: 'Understand relational database design, SQL querying, indices, transaction safety, and NoSQL document modelling.',
          estimatedHours: _adjustHours(8.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'web_sub_db1', title: 'Relational Database Schema Design & PostgreSQL basics'),
            RoadmapSubtopic(id: 'web_sub_db2', title: 'Joins, Aggregations, and SQL Optimization'),
            RoadmapSubtopic(id: 'web_sub_db3', title: 'MongoDB schema design & Mongoose modeling'),
            RoadmapSubtopic(id: 'web_sub_db4', title: 'Indexes and Query Execution Plans'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which JOIN returns all records from the left table and matched records from the right?',
                options: ['INNER JOIN', 'FULL JOIN', 'RIGHT JOIN', 'LEFT JOIN'],
                correctIndex: 3,
              ),
              QuizQuestion(
                question: 'Why are database indexes used?',
                options: ['To encrypt data', 'To speed up data retrieval', 'To compress disk space', 'To prevent duplicates'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));

    // Preference: DSA
    if (preferences.contains('Include DSA')) {
      sections.add(RoadmapSection(
        id: 'web_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. Data Structures & Algorithms',
        topics: [
          RoadmapTopic(
            id: 'web_top_dsa',
            title: 'Syllabus of DSA for Web Developers',
            description: 'Focus on core problem-solving structures: Arrays, Hashing, Trees, Graph traversals, and dynamic program designs.',
            estimatedHours: _adjustHours(12.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'web_sub_dsa1', title: 'Time and Space Complexity (Big O)'),
              RoadmapSubtopic(id: 'web_sub_dsa2', title: 'HashMaps, Arrays, and String Algorithms'),
              RoadmapSubtopic(id: 'web_sub_dsa3', title: 'Recursion, Tree Traversals (DFS/BFS)'),
              RoadmapSubtopic(id: 'web_sub_dsa4', title: 'Common Sorting and Searching Algorithms'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'What is the time complexity of searching in a perfectly balanced Binary Search Tree?',
                  options: ['O(1)', 'O(N)', 'O(log N)', 'O(N log N)'],
                  correctIndex: 2,
                ),
              ],
            ),
          )
        ],
      ));
    }

    // Preference: System Design
    if (preferences.contains('Include System Design')) {
      sections.add(RoadmapSection(
        id: 'web_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. System Design & Scalability',
        topics: [
          RoadmapTopic(
            id: 'web_top_sys',
            title: 'High-Level System Architecture',
            description: 'Learn concepts of horizontally scaling web services, distributed caching, database replication, load balancing.',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'web_sub_sys1', title: 'Load Balancers & Horizontal Scaling'),
              RoadmapSubtopic(id: 'web_sub_sys2', title: 'Caching strategies using Redis'),
              RoadmapSubtopic(id: 'web_sub_sys3', title: 'Database Replication and Sharding'),
              RoadmapSubtopic(id: 'web_sub_sys4', title: 'Message Queues (RabbitMQ/Kafka) for Async tasks'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'Which component distributes incoming client traffic across multiple servers?',
                  options: ['Database Indexer', 'Load Balancer', 'API Gateway', 'Reverse Proxy'],
                  correctIndex: 1,
                ),
              ],
            ),
          )
        ],
      ));
    }

    // Preference: DevOps
    if (preferences.contains('Include DevOps')) {
      sections.add(RoadmapSection(
        id: 'web_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. DevOps & Cloud Deployment',
        topics: [
          RoadmapTopic(
            id: 'web_top_devops',
            title: 'Containers & CI/CD Pipelines',
            description: 'Learn Docker containerization, writing Dockerfiles, configuring GitHub Actions CI/CD workflows, and hosting.',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'web_sub_dev1', title: 'Dockerizing Node.js and React Applications'),
              RoadmapSubtopic(id: 'web_sub_dev2', title: 'CI/CD Pipelines (GitHub Actions / GitLab)'),
              RoadmapSubtopic(id: 'web_sub_dev3', title: 'Cloud Deployments (Vercel, AWS EC2, or Docker Swarm)'),
              RoadmapSubtopic(id: 'web_sub_dev4', title: 'SSL, Custom Domains & Monitoring logs'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'What is Docker primarily used for?',
                  options: ['Writing code', 'Containerization of applications', 'CSS layouts', 'API Testing'],
                  correctIndex: 1,
                ),
              ],
            ),
          )
        ],
      ));
    }

    // Preference: AI/ML
    if (preferences.contains('Include AI/ML')) {
      sections.add(RoadmapSection(
        id: 'web_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. AI Integration in Web Apps',
        topics: [
          RoadmapTopic(
            id: 'web_top_ai',
            title: 'AI Models & Vector Databases',
            description: 'Integrate Large Language Models into modern websites. Build chat assistants and semantic searches using vector indexes.',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'web_sub_ai1', title: 'OpenAI / Gemini API Integration'),
              RoadmapSubtopic(id: 'web_sub_ai2', title: 'Vector Embeddings and Pinecone/ChromaDB basics'),
              RoadmapSubtopic(id: 'web_sub_ai3', title: 'RAG (Retrieval-Augmented Generation) Architecture'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'What does RAG stand for in the context of LLMs?',
                  options: ['Random Access Generation', 'Retrieval-Augmented Generation', 'Resource Allocated Grid', 'Routing Agent Gate'],
                  correctIndex: 1,
                ),
              ],
            ),
          )
        ],
      ));
    }

    // Preference: Include Projects / Final Capstone
    if (preferences.contains('Include Projects')) {
      sections.add(RoadmapSection(
        id: 'web_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. Capstone Project & Portfolio',
        topics: [
          RoadmapTopic(
            id: 'web_top_proj',
            title: 'Full-Stack E-commerce or SaaS Platform',
            description: 'Design and deploy a complete production-grade application featuring database models, secure checkout, and interactive charts.',
            estimatedHours: _adjustHours(15.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'web_sub_proj1', title: 'Architecture design & DB Schema setup'),
              RoadmapSubtopic(id: 'web_sub_proj2', title: 'Implementing user auth, database APIs & Stripe checkout'),
              RoadmapSubtopic(id: 'web_sub_proj3', title: 'Creating polished React dashboard with responsive layouts'),
              RoadmapSubtopic(id: 'web_sub_proj4', title: 'Deploying backend to AWS and frontend to Vercel'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'Which of the following is a secure way to store user passwords in a database?',
                  options: ['Plaintext', 'Base64 encoding', 'Bcrypt/Argon2 hashing with salt', 'MD5 encryption'],
                  correctIndex: 2,
                ),
              ],
            ),
          )
        ],
      ));
    }
  }

  static void _buildDataScienceRoadmap(List<RoadmapSection> sections, String level, List<String> preferences) {
    int sectionCounter = 1;

    sections.add(RoadmapSection(
      id: 'ds_sec_${sectionCounter++}',
      title: '1. Foundations (Python & Mathematics)',
      topics: [
        RoadmapTopic(
          id: 'ds_top_py',
          title: 'Python for Data Analysis',
          description: 'Learn NumPy for vector computations, Pandas for tabular data manipulation, and scripting.',
          estimatedHours: _adjustHours(8.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'ds_sub_py1', title: 'Python syntax, control flow, functions'),
            RoadmapSubtopic(id: 'ds_sub_py2', title: 'NumPy Arrays and vectorized matrix calculations'),
            RoadmapSubtopic(id: 'ds_sub_py3', title: 'Pandas DataFrames: Cleaning, merging, and filtering'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which Python library is optimized for handling n-dimensional numerical arrays?',
                options: ['Pandas', 'NumPy', 'Flask', 'Matplotlib'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
        RoadmapTopic(
          id: 'ds_top_stats',
          title: 'Probability & Applied Statistics',
          description: 'Understand central limit theorem, probability distributions, hypothesis testing, and regression analysis.',
          estimatedHours: _adjustHours(10.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'ds_sub_st1', title: 'Descriptive stats: Mean, Median, Variance, Std Dev'),
            RoadmapSubtopic(id: 'ds_sub_st2', title: 'Probability Distributions (Normal, Binomial, Poisson)'),
            RoadmapSubtopic(id: 'ds_sub_st3', title: 'A/B Testing, p-values, and Hypothesis Testing'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'In hypothesis testing, what is a p-value?',
                options: ['The probability of null hypothesis being correct', 'The probability of seeing the data assuming null is true', 'A parameter for performance', 'The percentage of errors'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));

    sections.add(RoadmapSection(
      id: 'ds_sec_${sectionCounter++}',
      title: '2. Machine Learning Core',
      topics: [
        RoadmapTopic(
          id: 'ds_top_ml',
          title: 'Supervised & Unsupervised Learning',
          description: 'Implement regression models, decision trees, random forests, SVMs, and K-Means clustering using Scikit-Learn.',
          estimatedHours: _adjustHours(12.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'ds_sub_ml1', title: 'Linear & Logistic Regression models'),
            RoadmapSubtopic(id: 'ds_sub_ml2', title: 'Trees, Forests, and XGBoost estimators'),
            RoadmapSubtopic(id: 'ds_sub_ml3', title: 'Clustering algorithms: K-Means, DBSCAN'),
            RoadmapSubtopic(id: 'ds_sub_ml4', title: 'Feature Scaling, Engineering, and Cross-Validation'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which algorithm is primarily used for classification/regression by building a forest of decision trees?',
                options: ['K-Means', 'Logistic Regression', 'Random Forest', 'SVM'],
                correctIndex: 2,
              ),
            ],
          ),
        ),
      ],
    ));

    // Dynamic preferences inject similar to Web Developer
    if (preferences.contains('Include DevOps')) {
      sections.add(RoadmapSection(
        id: 'ds_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. MLOps & Model Deployment',
        topics: [
          RoadmapTopic(
            id: 'ds_top_mlops',
            title: 'Model Deployment (MLflow, Docker, FastAPI)',
            description: 'Wrap machine learning models into APIs, containerize, and log model lifecycles.',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'ds_sub_mo1', title: 'Creating inference endpoints using FastAPI'),
              RoadmapSubtopic(id: 'ds_sub_mo2', title: 'Dockerizing Python ML environments'),
              RoadmapSubtopic(id: 'ds_sub_mo3', title: 'Model tracking and registry via MLflow'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'What is MLflow primarily used for?',
                  options: ['Plotting charts', 'Model lifecycle tracking and registry', 'CSS styles', 'Querying SQL database'],
                  correctIndex: 1,
                ),
              ],
            ),
          )
        ],
      ));
    }
  }

  static void _buildMobileDevRoadmap(List<RoadmapSection> sections, String level, List<String> preferences) {
    int sectionCounter = 1;

    sections.add(RoadmapSection(
      id: 'mob_sec_${sectionCounter++}',
      title: '1. Core Foundations (Dart & Flutter Basics)',
      topics: [
        RoadmapTopic(
          id: 'mob_top_dart',
          title: 'Dart Programming Language',
          description: 'Learn Object-Oriented Dart, static typing, lists/maps, asynchronous programming, and sound null safety.',
          estimatedHours: _adjustHours(6.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'mob_sub_da1', title: 'Classes, Mixins, Interfaces and Polymorphism'),
            RoadmapSubtopic(id: 'mob_sub_da2', title: 'Asynchronous Dart: Futures, Streams, Generators'),
            RoadmapSubtopic(id: 'mob_sub_da3', title: 'Sound Null Safety compilation rules'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which keyword is used to reuse class code across multiple hierarchies in Dart?',
                options: ['implements', 'extends', 'with (mixin)', 'abstract'],
                correctIndex: 2,
              ),
            ],
          ),
        ),
        RoadmapTopic(
          id: 'mob_top_widgets',
          title: 'Flutter UI: Layouts & Widgets',
          description: 'Master Widget architecture, Stateless vs Stateful widgets, Material Design, rows, columns, grids, and themes.',
          estimatedHours: _adjustHours(8.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'mob_sub_wi1', title: 'Understanding BuildContext & Widget Tree'),
            RoadmapSubtopic(id: 'mob_sub_wi2', title: 'Layout constraints (Row, Column, Stack, ListView)'),
            RoadmapSubtopic(id: 'mob_sub_wi3', title: 'Defining custom ThemeData & styling guides'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'In Flutter, what governs layout boundaries? (Constraints go down, ...)',
                options: ['Widgets go up', 'Sizes go up', 'Parents decide all', 'Children align free'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));

    sections.add(RoadmapSection(
      id: 'mob_sec_${sectionCounter++}',
      title: '2. State Management & Navigation',
      topics: [
        RoadmapTopic(
          id: 'mob_top_state',
          title: 'Global State (Riverpod / Provider)',
          description: 'Compare provider patterns, Riverpod provider families, reactivity, and caching API responses locally.',
          estimatedHours: _adjustHours(10.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'mob_sub_st1', title: 'StateNotifier, ChangeNotifier patterns'),
            RoadmapSubtopic(id: 'mob_sub_st2', title: 'Riverpod ConsumerWidgets & provider types'),
            RoadmapSubtopic(id: 'mob_sub_st3', title: 'Navigation 2.0 (GoRouter) and query parameters'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Which class in GoRouter is used to handle routing configurations?',
                options: ['MaterialApp', 'GoRouter', 'Navigator', 'RouteSettings'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));
    
    // Add additional sections based on preferences
    if (preferences.contains('Include System Design')) {
      sections.add(RoadmapSection(
        id: 'mob_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. Mobile Offline Sync & Design Patterns',
        topics: [
          RoadmapTopic(
            id: 'mob_top_sys',
            title: 'Local Caching & Clean Architecture',
            description: 'Learn Repository pattern, local DBs (Isar, SQLite), and offline state synchronizations.',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'mob_sub_sy1', title: 'Database structures using Isar/Hive'),
              RoadmapSubtopic(id: 'mob_sub_sy2', title: 'Clean Architecture folders (Data, Domain, Presentation)'),
              RoadmapSubtopic(id: 'mob_sub_sy3', title: 'Offline-first synchronizations with HTTP headers'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'Which architectural pattern separates business rules from database frameworks?',
                  options: ['Monolith', 'Clean Architecture', 'MVC Basic', 'Spaghetti Code'],
                  correctIndex: 1,
                ),
              ],
            ),
          )
        ],
      ));
    }
  }

  static void _buildCompetitiveProgrammingRoadmap(List<RoadmapSection> sections, String level, List<String> preferences) {
    int sectionCounter = 1;

    sections.add(RoadmapSection(
      id: 'cp_sec_${sectionCounter++}',
      title: '1. Language Proficiency & Basic DSA',
      topics: [
        RoadmapTopic(
          id: 'cp_top_cpp',
          title: 'C++ STL or Java Collections',
          description: 'Master fast I/O, vectors, maps, priority queues, and sorting algorithms in your target language.',
          estimatedHours: _adjustHours(8.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'cp_sub_stl1', title: 'Vectors, Sets, Unordered Maps'),
            RoadmapSubtopic(id: 'cp_sub_stl2', title: 'Iterators, binary search functions (lower_bound)'),
            RoadmapSubtopic(id: 'cp_sub_stl3', title: 'Custom sorting comparators'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'What is the average time complexity of lookups in an unordered_map?',
                options: ['O(1)', 'O(log N)', 'O(N)', 'O(N^2)'],
                correctIndex: 0,
              ),
            ],
          ),
        ),
      ],
    ));

    sections.add(RoadmapSection(
      id: 'cp_sec_${sectionCounter++}',
      title: '2. Advanced Algorithms & Mathematics',
      topics: [
        RoadmapTopic(
          id: 'cp_top_math',
          title: 'Number Theory & Combinatorics',
          description: 'Prime sieves, GCD (Euclidean), modular arithmetic, matrix exponentiation.',
          estimatedHours: _adjustHours(10.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'cp_sub_m1', title: 'Sieve of Eratosthenes for prime numbers'),
            RoadmapSubtopic(id: 'cp_sub_m2', title: 'Modular multiplicative inverse & Fermat\'s theorem'),
            RoadmapSubtopic(id: 'cp_sub_m3', title: 'Exponentiation in O(log Y) time'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Fermat\'s Little Theorem is primarily used to calculate which of the following?',
                options: ['Matrix multiplication', 'Modular inverse under prime modulo', 'Shortest paths', 'Maximum flow'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
        RoadmapTopic(
          id: 'cp_top_dp',
          title: 'Dynamic Programming (DP)',
          description: 'Recognize optimal substructure, memorization, tabular styles, Knapsack, and Digit DP.',
          estimatedHours: _adjustHours(14.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'cp_sub_dp1', title: '1D DP: Fibonacci & Staircases'),
            RoadmapSubtopic(id: 'cp_sub_dp2', title: '2D DP: Grid travels, LCS, Knapsack'),
            RoadmapSubtopic(id: 'cp_sub_dp3', title: 'DP on Trees & bitmask optimizations'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'What characterizes a problem that can be optimized using Dynamic Programming?',
                options: ['Linear runtime', 'Overlapping subproblems & optimal substructure', 'No dependencies', 'Random data order'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));
  }

  static void _buildCustomRoadmap(List<RoadmapSection> sections, String goal, String level, List<String> preferences) {
    int sectionCounter = 1;

    // Dynamically make custom roadmap sections containing the goal name
    sections.add(RoadmapSection(
      id: 'cus_sec_${sectionCounter++}',
      title: '1. Foundations of $goal',
      topics: [
        RoadmapTopic(
          id: 'cus_top_core',
          title: 'Core Fundamentals of $goal',
          description: 'Acquire introductory concepts, development tooling, syntax, and fundamental standards for $goal.',
          estimatedHours: _adjustHours(8.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'cus_sub_c1', title: 'Basic concepts and setup for $goal'),
            RoadmapSubtopic(id: 'cus_sub_c2', title: 'Key vocabulary, tooling, and architectures'),
            RoadmapSubtopic(id: 'cus_sub_c3', title: 'Writing initial scripts, configurations, or programs'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'What is the first step when starting with $goal?',
                options: ['Deploying production setups', 'Configuring the environment and tools', 'Optimizing database queries', 'Bypassing local tests'],
                correctIndex: 1,
              ),
            ],
          ),
        ),
      ],
    ));

    sections.add(RoadmapSection(
      id: 'cus_sec_${sectionCounter++}',
      title: '2. Intermediary Techniques & Workflows',
      topics: [
        RoadmapTopic(
          id: 'cus_top_work',
          title: 'Practical Workflows in $goal',
          description: 'Build medium-sized implementations, organize code structure, and apply error handling logic.',
          estimatedHours: _adjustHours(12.0, level),
          subtopics: [
            RoadmapSubtopic(id: 'cus_sub_w1', title: 'Modularizing code and configuration patterns'),
            RoadmapSubtopic(id: 'cus_sub_w2', title: 'Robust handling of error scenarios'),
            RoadmapSubtopic(id: 'cus_sub_w3', title: 'Integration testing and structural verification'),
          ],
          quiz: RoadmapQuiz(
            questions: [
              QuizQuestion(
                question: 'Why is modular structure preferred in production systems?',
                options: ['It slows execution', 'It increases complexity', 'It improves testability, readability, and reuse', 'It prevents compiler warnings'],
                correctIndex: 2,
              ),
            ],
          ),
        ),
      ],
    ));

    // Inject preferences in custom roadmap too
    if (preferences.contains('Include DSA')) {
      sections.add(RoadmapSection(
        id: 'cus_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. Data Structures & Problem Solving',
        topics: [
          RoadmapTopic(
            id: 'cus_top_dsa',
            title: 'Algorithmic Problem Solving for $goal',
            description: 'Learn time-space complexity and foundational data structures (lists, hash tables, and searches).',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'cus_sub_d1', title: 'Analyzing algorithms using Big O notation'),
              RoadmapSubtopic(id: 'cus_sub_d2', title: 'Working with core data structures'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'Which notation is used to describe worst-case time complexity?',
                  options: ['Big O', 'Alpha', 'Beta', 'Small omega'],
                  correctIndex: 0,
                ),
              ],
            ),
          )
        ],
      ));
    }

    if (preferences.contains('Include DevOps')) {
      sections.add(RoadmapSection(
        id: 'cus_sec_${sectionCounter++}',
        title: '${sectionCounter - 1}. DevOps, CI/CD, and Hosting',
        topics: [
          RoadmapTopic(
            id: 'cus_top_devops',
            title: 'Deployment Workflows',
            description: 'Automate build workflows, run testing, and containerize the environment for $goal.',
            estimatedHours: _adjustHours(8.0, level),
            subtopics: [
              RoadmapSubtopic(id: 'cus_sub_do1', title: 'Automating pipelines with GitHub actions'),
              RoadmapSubtopic(id: 'cus_sub_do2', title: 'Configuring containers and server deployments'),
            ],
            quiz: RoadmapQuiz(
              questions: [
                QuizQuestion(
                  question: 'What is the primary benefit of CI/CD?',
                  options: ['Longer build times', 'Faster, automated feedback on code changes', 'No need for code reviews', 'Increasing manual effort'],
                  correctIndex: 1,
                ),
              ],
            ),
          )
        ],
      ));
    }
  }

  static double _adjustHours(double baseHours, String level) {
    if (level == 'Beginner') return double.parse((baseHours * 1.4).toStringAsFixed(1));
    if (level == 'Advanced') return double.parse((baseHours * 0.8).toStringAsFixed(1));
    if (level == 'Expert') return double.parse((baseHours * 0.6).toStringAsFixed(1));
    return baseHours;
  }
}
