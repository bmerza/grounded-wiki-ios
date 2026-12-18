import Foundation

struct AskRequest: Codable {
    let query: String
    let language: String
    let limit: Int

    init(query: String, language: String = "en", limit: Int = 3) {
        self.query = query
        self.language = language
        self.limit = limit
    }
}

struct Snapshot: Codable, Hashable {
    let archive: String
    let title: String
    let date: String
    let uuid: String

    init(archive: String = "", title: String = "", date: String = "", uuid: String = "") {
        self.archive = archive; self.title = title; self.date = date; self.uuid = uuid
    }
}

struct Citation: Codable, Hashable {
    let article: String
    let section: String
    let sectionPath: String
    let path: String
    let anchor: String?
    let url: String
    let sourceURL: String
    let snapshotUUID: String
    let snapshotDate: String

    enum CodingKeys: String, CodingKey {
        case article, section, path, anchor, url
        case sectionPath = "section_path"
        case sourceURL = "source_url"
        case snapshotUUID = "snapshot_uuid"
        case snapshotDate = "snapshot_date"
    }

    init(article: String = "", section: String = "", sectionPath: String = "", path: String = "", anchor: String? = nil, url: String = "", sourceURL: String = "", snapshotUUID: String = "", snapshotDate: String = "") {
        self.article = article; self.section = section; self.sectionPath = sectionPath; self.path = path
        self.anchor = anchor; self.url = url; self.sourceURL = sourceURL; self.snapshotUUID = snapshotUUID; self.snapshotDate = snapshotDate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        article = try c.decodeIfPresent(String.self, forKey: .article) ?? ""
        section = try c.decodeIfPresent(String.self, forKey: .section) ?? ""
        sectionPath = try c.decodeIfPresent(String.self, forKey: .sectionPath) ?? ""
        path = try c.decodeIfPresent(String.self, forKey: .path) ?? ""
        anchor = try c.decodeIfPresent(String.self, forKey: .anchor)
        url = try c.decodeIfPresent(String.self, forKey: .url) ?? ""
        sourceURL = try c.decodeIfPresent(String.self, forKey: .sourceURL) ?? ""
        snapshotUUID = try c.decodeIfPresent(String.self, forKey: .snapshotUUID) ?? ""
        snapshotDate = try c.decodeIfPresent(String.self, forKey: .snapshotDate) ?? ""
    }
}

struct AnswerImage: Codable, Hashable, Identifiable {
    let path: String
    let url: String
    let kind: String
    let caption: String
    let alt: String
    let license: String
    let attribution: String
    var id: String { "\(path)|\(url)|\(caption)" }

    init(path: String = "", url: String = "", kind: String = "", caption: String = "", alt: String = "", license: String = "unknown", attribution: String = "") {
        self.path = path; self.url = url; self.kind = kind; self.caption = caption; self.alt = alt; self.license = license; self.attribution = attribution
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        path = try c.decodeIfPresent(String.self, forKey: .path) ?? ""
        url = try c.decodeIfPresent(String.self, forKey: .url) ?? ""
        kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? ""
        caption = try c.decodeIfPresent(String.self, forKey: .caption) ?? ""
        alt = try c.decodeIfPresent(String.self, forKey: .alt) ?? ""
        license = try c.decodeIfPresent(String.self, forKey: .license) ?? "unknown"
        attribution = try c.decodeIfPresent(String.self, forKey: .attribution) ?? ""
    }
}

struct AnswerFormula: Codable, Hashable {
    let tex: String
    let mathml: String
    let alt: String
    let media: AnswerImage?
    init(tex: String = "", mathml: String = "", alt: String = "", media: AnswerImage? = nil) {
        self.tex = tex; self.mathml = mathml; self.alt = alt; self.media = media
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        tex = try c.decodeIfPresent(String.self, forKey: .tex) ?? ""
        mathml = try c.decodeIfPresent(String.self, forKey: .mathml) ?? ""
        alt = try c.decodeIfPresent(String.self, forKey: .alt) ?? ""
        media = try c.decodeIfPresent(AnswerImage.self, forKey: .media)
    }
}

struct AnswerTable: Codable, Hashable {
    let headers: [[String]]
    let cells: [String]
    let caption: String
    init(headers: [[String]] = [], cells: [String] = [], caption: String = "") {
        self.headers = headers; self.cells = cells; self.caption = caption
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        headers = try c.decodeIfPresent([[String]].self, forKey: .headers) ?? []
        cells = try c.decodeIfPresent([String].self, forKey: .cells) ?? []
        caption = try c.decodeIfPresent(String.self, forKey: .caption) ?? ""
    }
}

struct AnswerUnit: Codable, Hashable, Identifiable {
    let unitType: String
    let text: String
    let citation: Citation
    let images: [AnswerImage]
    let formulas: [AnswerFormula]
    let table: AnswerTable?
    var id: String { "\(citation.path)|\(citation.anchor ?? "")|\(text.prefix(48))" }

    enum CodingKeys: String, CodingKey { case text, citation, images, formulas, table; case unitType = "unit_type" }
    init(unitType: String = "", text: String = "", citation: Citation = Citation(), images: [AnswerImage] = [], formulas: [AnswerFormula] = [], table: AnswerTable? = nil) {
        self.unitType = unitType; self.text = text; self.citation = citation; self.images = images; self.formulas = formulas; self.table = table
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        unitType = try c.decodeIfPresent(String.self, forKey: .unitType) ?? ""
        text = try c.decodeIfPresent(String.self, forKey: .text) ?? ""
        citation = try c.decodeIfPresent(Citation.self, forKey: .citation) ?? Citation()
        images = try c.decodeIfPresent([AnswerImage].self, forKey: .images) ?? []
        formulas = try c.decodeIfPresent([AnswerFormula].self, forKey: .formulas) ?? []
        table = try c.decodeIfPresent(AnswerTable.self, forKey: .table)
    }
}

struct NearbyArticle: Codable, Hashable, Identifiable {
    let title: String
    let path: String
    let url: String
    let snippet: String
    var id: String { path.isEmpty ? title : path }
    init(title: String = "", path: String = "", url: String = "", snippet: String = "") { self.title = title; self.path = path; self.url = url; self.snippet = snippet }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        path = try c.decodeIfPresent(String.self, forKey: .path) ?? ""
        url = try c.decodeIfPresent(String.self, forKey: .url) ?? ""
        snippet = try c.decodeIfPresent(String.self, forKey: .snippet) ?? ""
    }
}

struct AskResponse: Codable, Hashable {
    let query: String
    let language: String
    let snapshot: Snapshot
    let refused: Bool
    let reason: String?
    let units: [AnswerUnit]
    let nearby: [NearbyArticle]
    init(query: String = "", language: String = "en", snapshot: Snapshot = Snapshot(), refused: Bool = false, reason: String? = nil, units: [AnswerUnit] = [], nearby: [NearbyArticle] = []) {
        self.query = query; self.language = language; self.snapshot = snapshot; self.refused = refused; self.reason = reason; self.units = units; self.nearby = nearby
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        query = try c.decodeIfPresent(String.self, forKey: .query) ?? ""
        language = try c.decodeIfPresent(String.self, forKey: .language) ?? "en"
        snapshot = try c.decodeIfPresent(Snapshot.self, forKey: .snapshot) ?? Snapshot()
        refused = try c.decodeIfPresent(Bool.self, forKey: .refused) ?? false
        reason = try c.decodeIfPresent(String.self, forKey: .reason)
        units = try c.decodeIfPresent([AnswerUnit].self, forKey: .units) ?? []
        nearby = try c.decodeIfPresent([NearbyArticle].self, forKey: .nearby) ?? []
    }
}

struct ArchiveInfo: Codable, Hashable {
    let name: String; let title: String; let path: String; let uuid: String; let flavour: String; let language: String; let snapshotDate: String
    let entryCount: Int; let articleCount: Int; let mediaCount: Int; let hasFulltextIndex: Bool; let hasTitleIndex: Bool
    enum CodingKeys: String, CodingKey {
        case name, title, path, uuid, flavour, language
        case snapshotDate = "snapshot_date"; case entryCount = "entry_count"; case articleCount = "article_count"; case mediaCount = "media_count"
        case hasFulltextIndex = "has_fulltext_index"; case hasTitleIndex = "has_title_index"
    }
    init(name: String = "", title: String = "", path: String = "", uuid: String = "", flavour: String = "", language: String = "", snapshotDate: String = "", entryCount: Int = 0, articleCount: Int = 0, mediaCount: Int = 0, hasFulltextIndex: Bool = false, hasTitleIndex: Bool = false) {
        self.name = name; self.title = title; self.path = path; self.uuid = uuid; self.flavour = flavour; self.language = language; self.snapshotDate = snapshotDate
        self.entryCount = entryCount; self.articleCount = articleCount; self.mediaCount = mediaCount; self.hasFulltextIndex = hasFulltextIndex; self.hasTitleIndex = hasTitleIndex
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        path = try c.decodeIfPresent(String.self, forKey: .path) ?? ""
        uuid = try c.decodeIfPresent(String.self, forKey: .uuid) ?? ""
        flavour = try c.decodeIfPresent(String.self, forKey: .flavour) ?? ""
        language = try c.decodeIfPresent(String.self, forKey: .language) ?? ""
        snapshotDate = try c.decodeIfPresent(String.self, forKey: .snapshotDate) ?? ""
        entryCount = try c.decodeIfPresent(Int.self, forKey: .entryCount) ?? 0
        articleCount = try c.decodeIfPresent(Int.self, forKey: .articleCount) ?? 0
        mediaCount = try c.decodeIfPresent(Int.self, forKey: .mediaCount) ?? 0
        hasFulltextIndex = try c.decodeIfPresent(Bool.self, forKey: .hasFulltextIndex) ?? false
        hasTitleIndex = try c.decodeIfPresent(Bool.self, forKey: .hasTitleIndex) ?? false
    }
}

struct HealthCache: Codable, Hashable {
    let articles: Int
    let dbSizeBytes: Int64
    enum CodingKeys: String, CodingKey { case articles; case dbSizeBytes = "db_size_bytes" }
    init(articles: Int = 0, dbSizeBytes: Int64 = 0) { self.articles = articles; self.dbSizeBytes = dbSizeBytes }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        articles = try c.decodeIfPresent(Int.self, forKey: .articles) ?? 0
        dbSizeBytes = try c.decodeIfPresent(Int64.self, forKey: .dbSizeBytes) ?? 0
    }
}

struct HealthResponse: Codable, Hashable {
    let status: String
    let service: String
    let archive: ArchiveInfo
    let cache: HealthCache
    init(status: String = "ok", service: String = "grounded-wiki-ios", archive: ArchiveInfo = ArchiveInfo(), cache: HealthCache = HealthCache()) {
        self.status = status; self.service = service; self.archive = archive; self.cache = cache
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        status = try c.decodeIfPresent(String.self, forKey: .status) ?? "ok"
        service = try c.decodeIfPresent(String.self, forKey: .service) ?? "grounded-wiki-ios"
        archive = try c.decodeIfPresent(ArchiveInfo.self, forKey: .archive) ?? ArchiveInfo()
        cache = try c.decodeIfPresent(HealthCache.self, forKey: .cache) ?? HealthCache()
    }
}

struct APIErrorMessage: Codable, Hashable { let code: String?; let message: String? }
struct APIErrorBody: Codable, Hashable { let error: APIErrorMessage? }
