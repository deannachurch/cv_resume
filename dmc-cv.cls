\ProvidesClass{dmc-cv}[2022/10/25 CV class]
\NeedsTeXFormat{LaTeX2e}

%updating to match friggeri-cv-x, just commenting stuff out for now, not adding A4 option
%\DeclareOption{print}{\def\@cv@print{}}
%\DeclareOption*{%
%  \PassOptionsToClass{\CurrentOption}{article}%
%}


\ProcessOptions\relax
\LoadClass{article}


%%%%%%%%%%
% Colors %
%%%%%%%%%%

\RequirePackage{xcolor}

\definecolor{white}{RGB}{255,255,255}

\definecolor{darkgray}{HTML}{333333}
\definecolor{gray}{HTML}{4D4D4D}
\definecolor{lightgray}{HTML}{999999}

\definecolor{green}{HTML}{C2E15F}
\definecolor{orange}{HTML}{FDA333}
\definecolor{purple}{HTML}{D3A4F9}
\definecolor{red}{HTML}{FB4485}
\definecolor{blue}{HTML}{6CE0F1}
\definecolor{fblue}{HTML}{3D539E}
\definecolor{tblue}{HTML}{55ACEE}
\definecolor{lblue}{HTML}{0077B5}
\definecolor{ghblue}{HTML}{A6B8D4}
\definecolor{bskyblue}{HTML}{1185FE}

%\ifdefined\@cv@print
%  \colorlet{green}{gray}
%  \colorlet{orange}{gray}
%  \colorlet{purple}{gray}
%  \colorlet{brown}{gray}
%  \colorlet{red}{gray}
%  \colorlet{blue}{gray}
%  \colorlet{fillheader}{white}
%  \colorlet{header}{gray}
%\else
%  \colorlet{fillheader}{gray}
%\colorlet{header}{white}
%\fi
%\colorlet{textcolor}{gray}
%\colorlet{headercolor}{gray}

\ifdefined\@dmc-cv@lightheader
  \colorlet{fillheader}{white}
  \colorlet{header}{gray}
\else
  \colorlet{fillheader}{gray}
  \colorlet{header}{white}
\fi 

\ifdefined\@dmc-cv@nocolors
  \colorlet{green}{gray}
  \colorlet{orange}{gray}
  \colorlet{purple}{gray}
  \colorlet{brown}{gray}
  \colorlet{red}{gray}
  \colorlet{blue}{gray}
  \colorlet{fblue}{gray}
  \colorlet{tblue}{gray}
  \colorlet{lblue}{gray}
  \colorlet{ghblue}{gray}
\fi

\colorlet{textcolor}{gray}
\colorlet{headercolor}{gray}

%%%%%%%%%
% Fonts %
%%%%%%%%%

\RequirePackage[quiet]{fontspec}
%\RequirePackage[math-style=TeX,vargreek-shape=unicode]{unicode-math}
\RequirePackage[math-style=TeX]{unicode-math}

\newfontfamily\bodyfont[]{Helvetica Neue}
\newfontfamily\thinfont[]{Helvetica Neue UltraLight}
\newfontfamily\headingfont[]{Helvetica Neue Condensed Bold}
%\newfontfamily\bodyfont[]{Roboto}
%\newfontfamily\thinfont[]{Roboto Thin}
%\newfontfamily\headingfont[]{Roboto Condensed Bold}

\defaultfontfeatures{Mapping=tex-text}
\setmainfont[Mapping=tex-text, Color=textcolor]{Helvetica Neue Light}
%\setmainfont[Mapping=tex-text, Color=textcolor]{Roboto Light}

%\setmathfont{XITS Math}

%%%%%%%%%%
% Header %
%%%%%%%%%%

\RequirePackage{tikz}
\usetikzlibrary{svg.path}

\newcommand{\rolefont}{%
  \fontsize{12pt}{24pt}\selectfont%
  \thinfont%
  \color{white}%
}

\newcommand{\header}[3]{%
  \begin{tikzpicture}[remember picture,overlay]
    \node [rectangle, fill=fillheader, anchor=north, minimum width=\paperwidth, minimum height=4cm] (box) at (current page.north){};
    \node [anchor=center] (name) at (box) {%
      \fontsize{40pt}{72pt}\color{header}%
      {\thinfont #1}{\bodyfont  #2}
    };
    \node [anchor=north] at (name.south) {%
      \fontsize{14pt}{24pt}\color{header}%
      \thinfont #3%
    };
  \end{tikzpicture}
  \vspace{2.5cm}
  \vspace{-2\parskip}
}


%%%%%%%%%%%%%
% Structure %
%%%%%%%%%%%%%
\RequirePackage{parskip}

%don't make headers different color- only orange (maybe plum later)
\newcounter{colorCounter}
\def\@sectioncolor#1#2#3{%
  {%
    \color{%
      \ifcase\value{colorCounter}%
        orange\or%
        orange\or%
        orange\or%
        orange\or%
        orange\or%
        orange\or%
        orange\or%
        orange\or%
        orange\or%
        orange\else%
        headercolor\fi%
    } #1#2#3%
  }%
  \stepcounter{colorCounter}%
}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Page-1 vs later-page width
% The geometry margin (below) is the narrow one used from page 2 on. On page 1
% the main column is pushed right by \asideshift (via \leftskip) to clear the
% sidebar. Each heading/entry records its page with a zref label; when the
% previous run put it on page 2+, the indent is switched off from there on.
% Needs two xelatex runs to settle (the makefile does this).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
\RequirePackage{zref-abspage,zref-user}
\newlength{\asideshift}\setlength{\asideshift}{4.6cm} % 6.1cm page-1 margin - 1.5cm later margin
\newlength{\datewidth}\setlength{\datewidth}{2.69cm}  % date column in entries
\newif\if@pageonelayout \@pageonelayouttrue
\newif\if@pagechkmark
\newcounter{dmcpagechk}
\AtBeginDocument{\global\leftskip=\asideshift}
% \@pagecheck goes before a heading/entry (vertical mode). If last run put this
% item on page 2+, break the page here and switch to full width. Forcing the
% break keeps the item on page 2 even though it is shorter at full width, so
% the layout doesn't flip-flop between runs.
\newcommand{\@pagecheck}{%
  \if@pageonelayout
    \stepcounter{dmcpagechk}%
    \ifnum\zref@extractdefault{dmcpage\thedmcpagechk}{abspage}{1}>1
      \par\newpage
      \global\@pageonelayoutfalse
      \global\leftskip=\z@
    \fi
    \global\@pagechkmarktrue
  \fi}
% \@pagemark goes inside the item's paragraph so the label gets its real page.
\newcommand{\@pagemark}{%
  \if@pagechkmark
    \zlabel{dmcpage\thedmcpagechk}%
    \global\@pagechkmarkfalse
  \fi}
% Width of an entry's content box: line width minus date column (minus indent on page 1)
\newcommand{\@entrywidth}{\dimexpr\hsize-\leftskip-\datewidth\relax}

\renewcommand{\section}[1]{
  \par\@pagecheck\vspace{\parskip}
  {%
    \leavevmode\@pagemark
    \LARGE\headingfont\color{headercolor}%
    \@sectioncolor #1%
  }
  \par\vspace{\parskip}
}

\renewcommand{\subsection}[1]{
  \par\vspace{.5\parskip}%
  {\@pagecheck\leavevmode\@pagemark\Large\headingfont\color{headercolor} #1}
  \par\vspace{.25\parskip}%
}

\renewcommand{\subsubsection}[2]{
  \par\vspace{.5\parskip}%
  {\@pagecheck\leavevmode\@pagemark\Large\headingfont\color{headercolor} #2}
  \par\vspace{.25\parskip}%
}

\pagestyle{empty}


%%%%%%%%%%%%%%%%%%%%
% List environment %
%%%%%%%%%%%%%%%%%%%%

\setlength{\tabcolsep}{0pt}
% Entries used to be rows of a tabular*, but a tabular* can't break across
% pages: when the whole table didn't fit in the remaining space, LaTeX moved
% it as one block to the next page, leaving the section heading orphaned and
% the rest of the column blank. Laying each entry out as its own paragraph
% (date, then \hfill, then a fixed-width parbox of content) reproduces the
% same two-column look but lets LaTeX break the page between entries.
\newenvironment{entrylist}{%
  \par
}{%
  \par
}

% CV vs resume switches for the shared files in sections/.
% dmc_cv.tex sets \cvmodetrue; the resume leaves it false.
\newif\ifcvmode
\newcommand{\cvonly}[1]{\ifcvmode#1\fi}
\newcommand{\resumeonly}[1]{\ifcvmode\else#1\fi}

%didn't change this, A4 stuff in friggeri-x
\renewcommand{\bfseries}{\headingfont\color{headercolor}}
\newcommand{\entry}[4]{%
  \par\@pagecheck\noindent\@pagemark#1\hfill\parbox[t]{\@entrywidth}{%
    \textbf{#2}%
    \hfill%5
    {\footnotesize\addfontfeature{Color=lightgray} #3}\\%
    #4\vspace{\parsep}%
  }\par}
\newcommand{\smallentry}[3]{%
  \par\@pagecheck\noindent\@pagemark#1\hfill\parbox[t]{\@entrywidth}{%
    \textbf{#2}%
    \hfill%
    {\footnotesize\addfontfeature{Color=lightgray} #3}\\%
  }\par}

%%%%%%%%%%%%%%
% Side block %
%%%%%%%%%%%%%%

\RequirePackage[absolute,overlay]{textpos}
\setlength{\TPHorizModule}{1cm}
\setlength{\TPVertModule}{1cm}
\newenvironment{aside}{%
  \let\oldsection\section
  \renewcommand{\section}[1]{
    \par\vspace{\baselineskip}{\Large\headingfont\color{headercolor} ##1}
  }
  \begin{textblock}{4.1}(1.5, 4.33)%changed default from 3.6->4.1- this allows email to print without overflow- note,this works.
  %\begin{textblock}{3.6}(1.0, 4.33)
  \begin{flushright}
  \obeycr
}{%
  \restorecr
  \end{flushright}
  \end{textblock}
  \let\section\oldsection
}

%%%%%%%%%%%%%%%%
% Bibliography %
%%%%%%%%%%%%%%%%
%didn't mess with this much- especially as this is already set up to seperate preprints from published articles

%\RequirePackage[style=verbose, maxnames=99, sorting=ydnt]{biblatex}
\RequirePackage[style=authoryear, maxnames=99, backend=biber, sorting=ydnt]{biblatex}

\DeclareFieldFormat[article]{title}{#1\par}
\DeclareFieldFormat[unpublished]{title}{#1\par}
\DeclareFieldFormat[book]{title}{#1\par}
\DeclareFieldFormat[inproceedings]{title}{#1\par}
\DeclareFieldFormat[misc]{title}{#1\par}
\DeclareFieldFormat[report]{title}{#1\par}

\DeclareBibliographyDriver{article}{%
  \printfield{title}%
  \newblock%
  \printnames{author}%
  \par%
  \newblock%
  {%
    \footnotesize\addfontfeature{Color=lightgray}\itshape%
    \usebibmacro{journal+issuetitle}%
    \setunit{\space}%
    \printfield{pages}%
    \newunit%
    \printlist{publisher}%
    \setunit*{\addcomma\space}%
    \printfield{year}%
    \newunit%
  }
  \par\vspace{0.3\baselineskip}
}

\DeclareBibliographyDriver{unpublished}{%
  \printfield{title}%
  \newblock%
  \printnames{author}%
  \par%
  \newblock%
  {%
    \footnotesize\addfontfeature{Color=lightgray}\itshape%
    \usebibmacro{journal+issuetitle}%
    \setunit{\space}%
    \printfield{pages}%
    \newunit%
    \printlist{publisher}%
    \setunit*{\addcomma\space}%
    \printfield{year}%
    \newunit%
  }
  \par\vspace{0.3\baselineskip}
}

\DeclareBibliographyDriver{book}{%
  \printfield{title}%
  \newblock%
  \printnames{author}%
  \par%
  \newblock%
  {%
    \footnotesize\addfontfeature{Color=lightgray}\itshape%
    \printlist{publisher}%
    \setunit*{\addcomma\space}%
    \printfield{note}%
    \setunit*{\addcomma\space}%
    \printfield{year}%
    \setunit{\addcomma\space}%
    \printlist{location}%
    \newunit%
  }
  \par\vspace{0.3\baselineskip}
}


\DeclareBibliographyDriver{inproceedings}{%
  \printfield{title}%
  \newblock%
  \printnames{author}%
  \par%
  \newblock%
  {%
    \footnotesize\addfontfeature{Color=lightgray}%
    \printfield{booktitle}%
    \setunit{\addcomma\space}%
    \printfield{year}%
    \setunit{\addcomma\space}%
    \printlist{location}%
    \newunit%
  }
  \par\vspace{0.3\baselineskip}
}

\DeclareBibliographyDriver{misc}{%
  \printfield{title}%
  \newblock%
  \printnames{author}%
  \par%
  \newblock%
  {%
    \footnotesize\addfontfeature{Color=lightgray}\itshape%
    \printfield{booktitle}%
    \setunit*{\addcomma\space}%
    \printfield{note}%
    \setunit*{\addcomma\space}%
    \printfield{year}%
    \setunit{\addcomma\space}%
    \printlist{location}%
    \newunit%
  }
  \par\vspace{0.3\baselineskip}
}

\DeclareBibliographyDriver{report}{%
  \printfield{title}%
  \newblock%
  \printnames{author}%
  \par%
  \newblock%
  {%
    \footnotesize\addfontfeature{Color=lightgray}\itshape%
    \printfield{type}%
    \setunit{\space}%
    \printfield{number}%
    \setunit{\addcomma\space}%
    \printfield{year}%
    \newunit%
  }
  \par\vspace{0.3\baselineskip}
}

\DeclareNameFormat{author}{%
  \small\addfontfeature{Color=lightgray}%
  \ifgiveninits
    {\usebibmacro{name:given-family}
      {\namepartfamily}
      {\namepartgiveni}
      {\namepartprefix}
      {\namepartsuffix}}
    {\usebibmacro{name:given-family}
      {\namepartfamily}
      {\namepartgiven}
      {\namepartprefix}
      {\namepartsuffix}}%
  \usebibmacro{name:andothers}}

%\DeclareNameFormat{author}{%
%  \small\addfontfeature{Color=lightgray}%
%  \ifblank{#3}{}{#3\space}#1%
%  \ifthenelse{\value{listcount}<\value{liststop}}
%    {\addcomma\space}
%    {}%
%}

\defbibheading{bibheading}[\bibname]{%
   \subsubsection*{#1}
   \markboth{#1}{#1}
}

%\newcommand{\printbibsection}[2]{
%  \begin{refsection}
%    \nocite{*}
%    \printbibliography[sorting=chronological, type={#1}, title={#2}, heading=bibheading]
%  \end{refsection}
%}

%\DeclareSortingTemplate{ymdt}{
%  \sort[direction=descending]{
%    \field{year}
%    \field{month}
%  }
%}

%%%%%%%%%%%%%%%%
% Other tweaks %
%%%%%%%%%%%%%%%%

\RequirePackage[left=1.5cm,top=2cm,right=1.0cm,bottom=2.5cm,nohead,nofoot]{geometry}
\usepackage[]{}
\RequirePackage{hyperref}
%\hypersetup{
%    colorlinks=false,
%    linkcolor=red,
%    citecolor=red,
%    filecolor=red,
%    urlcolor = red}

\hypersetup{
	hidelinks,
	%colorlinks,
	linkcolor=red,
	citecolor=red,
	filecolor=red,
	urlcolor = blue
}

% Newcommands for glyph printing
\RequirePackage{graphicx}
\RequirePackage{marvosym} % \Mobilefone, \Letter, etc.

% Add a Google-style pin
\newcommand*{\pin}{%
  \textcolor{gray}{\includegraphics[height=1em]{resources/pin}}%
}

% Add fb logo
\newcommand*{\flogo}{%
  \textcolor{fblue}{\includegraphics[height=1em]{resources/f_logo}}%
}

% Add twitter logo
\newcommand*{\tlogo}{%
  \textcolor{tblue}{\includegraphics[height=1em]{resources/twitter_logo}}%
}

% Add bluesky logo (butterfly drawn with TikZ; no image file needed)
\newcommand*{\blogo}{%
  \raisebox{-0.1em}{\begin{tikzpicture}[scale=0.017,yscale=-1]
    \fill[bskyblue] svg {m135.72 44.03c66.496 49.921 138.02 151.14 164.28 205.46 26.262-54.316 97.782-155.54 164.28-205.46 47.98-36.021 125.72-63.892 125.72 24.795 0 17.712-10.155 148.79-16.111 170.07-20.703 73.984-96.144 92.854-163.25 81.433 117.3 19.964 147.14 86.092 82.697 152.22-122.39 125.59-175.91-31.511-189.63-71.766-2.514-7.3797-3.6904-10.832-3.7077-7.8964-0.0174-2.9357-1.1937 0.51669-3.7077 7.8964-13.714 40.255-67.233 197.36-189.63 71.766-64.444-66.128-34.605-132.26 82.697-152.22-67.108 11.421-142.55-7.4491-163.25-81.433-5.9562-21.282-16.111-152.36-16.111-170.07 0-88.687 77.742-60.816 125.72-24.795z};
  \end{tikzpicture}}%
}

% Add scholar logo (generic mortarboard drawn with TikZ)
\definecolor{scblue}{HTML}{4285F4}
\newcommand*{\sclogo}{%
  \raisebox{-0.1em}{\begin{tikzpicture}[x=1em,y=1em]
    \fill[scblue] (0,0.62) -- (0.5,0.88) -- (1,0.62) -- (0.5,0.36) -- cycle;
    \fill[scblue] (0.22,0.48) -- (0.22,0.2) to[bend right=30] (0.78,0.2) -- (0.78,0.48) -- (0.5,0.34) -- cycle;
    \draw[scblue,line width=0.06em] (0.9,0.6) -- (0.9,0.28);
  \end{tikzpicture}}%
}

% Add ORCID iD logo (green circle, white "iD")
\definecolor{orgreen}{HTML}{A6CE39}
\newcommand*{\orlogo}{%
  \raisebox{-0.1em}{\begin{tikzpicture}[x=1em,y=1em]
    \fill[orgreen] (0.5,0.5) circle (0.5);
    \node[white,font=\bfseries\fontsize{6pt}{6pt}\selectfont,inner sep=0] at (0.5,0.48) {\textcolor{white}{iD}};
  \end{tikzpicture}}%
}

% Add linkedin logo
\newcommand*{\llogo}{%
  \textcolor{lblue}{\includegraphics[height=1em]{resources/linkedin_logo}}%
}

% Add github logo
\newcommand*{\ghlogo}{%
  \textcolor{ghblue}{\includegraphics[height=1em]{resources/gh_logo}}%
}

% A fix for \href{}{} colors not working with fontspec
\makeatletter
\def\HyColor@@@@UseColor#1\@nil{\addfontfeatures{Color=#1}}
\makeatother
