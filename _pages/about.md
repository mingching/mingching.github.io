---
permalink: /
title: ""
excerpt: ""
author_profile: true
redirect_from: 
  - /about/
  - /about.html
---

<span class='anchor' id='about-me'></span>

<div class="hero">
  <span class="hero__blob hero__blob--1" aria-hidden="true"></span>
  <span class="hero__blob hero__blob--2" aria-hidden="true"></span>
  <div class="hero__heading">
    <h1 class="hero__name">Dr. Ming-Ching Chang</h1>
    <img class="hero__chinese-name" src="{{ '/images/mcc_name_160.jpg' | relative_url }}" alt="張明清" width="528" height="160">
  </div>

  <nav class="hero__links" aria-label="Contact and research">
    <a href="{{ '/CV_Ming-Ching_Chang.pdf' | relative_url }}" target="_blank" rel="noopener">CV</a>
    <a href="mailto:{{ site.author.email }}" target="_self">Email</a>
    <a href="{{ site.author.googlescholar | escape }}" target="_blank" rel="noopener">Google Scholar</a>
  </nav>

  <div class="hero__intro" markdown="1">
I am an Associate Professor with tenure in the [Department of Computer Science](https://www.albany.edu/computer-science) at the [University at Albany, State University of New York](https://www.albany.edu/). I co-direct the [Computer Vision and Machine Learning Lab](https://ua-cvml.github.io/). My research interests include computer vision, multimodal foundation models, trustworthy and agentic AI, media forensics, secure and privacy-preserving AI, and video analytics.

Before joining UAlbany, I was a Computer Scientist at GE Global Research Center and an Assistant Researcher at the Industrial Technology Research Institute in Taiwan. I received my Ph.D. from Brown University, and my M.S. and B.S. degrees from National Taiwan University.

My group asks what must be true before people rely on an AI system: whether its input is real, whether its answer rests on evidence, whether private data stays protected, and whether an AI agent can check its work fast enough to be useful. We test these ideas in health, transportation, and public information, with projects supported by government, industry, and academic partners. In 2027 I will lead a new project with IBM Research on memory reuse for multi-agent AI.
  </div>

  <div class="hero__interests">
    <span class="tag-chip">Trustworthy AI</span>
    <span class="tag-chip">Agentic AI</span>
    <span class="tag-chip">Multimodal Foundation Models</span>
    <span class="tag-chip">Computer Vision</span>
    <span class="tag-chip">Media Forensics</span>
    <span class="tag-chip">Secure and Private AI</span>
    <span class="tag-chip">Video Analytics</span>
    <span class="tag-chip">AI for Health and Transportation</span>
  </div>

  {% include stats-row.html %}

</div>

<span class='anchor' id='publications'></span>

# 📝 Selected Recent Publications

{% include pub-groups.html %}

<span class='anchor' id='journal-publications'></span>

# 📖 Journal Papers

{% include journal-publications.html %}

<span class='anchor' id='prestigious-conference-papers'></span>

# 🏆 Prestigious Conference Papers

{% include prestigious-publications.html %}

<span class='anchor' id='short-papers-abstracts'></span>

# Short Papers and Abstracts

{% include abstract-publications.html %}

<span class='anchor' id='papers-with-code'></span>

# 💻 Papers with Code

{% include resource-publications.html items=site.data.paper_resources.code_papers label="Papers with verified GitHub code" icon="github" %}

<span class='anchor' id='papers-with-datasets'></span>

# 🗂️ Papers with Datasets

{% include resource-publications.html items=site.data.paper_resources.dataset_papers label="Papers with publicly available datasets" icon="dataset" %}

<span class='anchor' id='patents'></span>

# ⚖️ Patents <span class="pub-topic__count">{{ site.data.publication_stats.patents }} formal records</span>

<div class="searchable-records">
{% include record-search.html kind="patent" label="Search patent records" hint="Title, inventor, patent number, or year" %}
<p class="scholar-pub-meta">A record may appear under several countries if the same invention has filings or grants in each. Search results count each record once.</p>
{% include patent-records.html country="US" label="US Patent Records" %}

{% include patent-records.html country="Taiwan" label="Taiwan Patent Records" %}

{% include patent-records.html country="China" label="China Patent Records" %}
</div>

<span class='anchor' id='disclosures'></span>

# 📄 Patent Disclosures <span class="pub-topic__count">{{ site.data.patent_disclosures | size }} records</span>

<div class="searchable-records">
{% include record-search.html kind="disclosure" label="Search patent disclosures" hint="Title, inventor, docket number, or year" %}
{% include patent-disclosures.html %}
</div>

# 📚 All Publications

## Browse by research topic

{% include scholar-pub-groups.html %}

<span class='anchor' id='browse-by-year'></span>

## All Publications: Browse by Year

{% include legacy-pub-years.html %}

{% comment %} To hide Teaching or Professional Service, delete its block here and its link in _data/navigation.yml. {% endcomment %}
<span class='anchor' id='teaching'></span>

# 🎓 Teaching

{% include teaching-list.html %}

<span class='anchor' id='service'></span>

# 🤝 Professional Service

{% include service-list.html %}

<span class='anchor' id='global-reach'></span>

# 🌍 Global Reach

<div class="global-reach" markdown="1">
  <div class="global-reach__intro">
    <p class="global-reach__eyebrow">LIVE VISITOR COUNTER</p>
    <h2>Where visitors come from</h2>
    <p>Country-level visits to this website. Select the counter to view its public geographic summary.</p>
  </div>
  <a class="global-reach__counter" href="https://info.flagcounter.com/5V0F" target="_blank" rel="noopener" aria-label="View public geographic visitor summary from Flag Counter">
    <img src="https://s05.flagcounter.com/count2/5V0F/bg_FFFFFF/txt_000000/border_CCCCCC/columns_2/maxflags_10/viewers_0/labels_0/pageviews_0/flags_0/percent_0/" alt="Visitor countries and total visits" loading="lazy">
  </a>
</div>
